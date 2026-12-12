#!/usr/bin/env perl
use strict;
use warnings;
use Cwd qw(abs_path);
use File::Basename qw(dirname);
use Getopt::Long qw(GetOptionsFromArray);
use Pod::Usage qw(pod2usage);
use POSIX qw(uname);

# Darwin implementation of the buildid, inspect and undefined protocols used
# by the module metadata writer and iocsh.bash. All inspection is static.
my $arch = (uname())[4];
my (%images, %cached, %visited, %selected, %exports, %export_images);
my ($base, $modules, $vendor, $executable, $mode);
my $findings = 0;

sub lines {
    my (@cmd) = @_;
    open my $in, '-|', @cmd or die "Cannot execute $cmd[0]: $!\n";
    my @result = <$in>;
    close $in or die "@cmd failed ($?)\n";
    return @result;
}

sub image_info {
    my ($path) = @_;
    return $images{$path} if exists $images{$path};
    my $image = { paths => [], loads => [] };
    my $command = '';
    my $header = 0;
    for (lines('/usr/bin/otool', '-arch', $arch, '-l', $path)) {
        $header = 1 if /^Load command \d+/;
        $command = $1 if /^\s*cmd (LC_\w+)/;
        if ($command eq 'LC_UUID' && /^\s*uuid ([-0-9a-fA-F]{36})\s*$/) {
            ($image->{id} = lc $1) =~ tr/-//d;
        } elsif ($command eq 'LC_RPATH' && /^\s*path (.*) \(offset \d+\)/) {
            push @{$image->{paths}}, $1;
        } elsif (/^\s*name (.*) \(offset \d+\)/) {
            my $name = $1;
            if ($command =~ /^LC_(?:LOAD(?:_WEAK)?|REEXPORT|LOAD_UPWARD)_DYLIB$/) {
                push @{$image->{loads}}, [$name, $command eq 'LC_LOAD_WEAK_DYLIB'];
            }
        }
    }
    $header or die "No $arch Mach-O load commands in $path\n";
    return $images{$path} = $image;
}

sub expand_path {
    my ($path, $loader) = @_;
    $path =~ s{^\@loader_path(?=/|$)}{$loader};
    $path =~ s{^\@executable_path(?=/|$)}{$executable} if defined $executable;
    return $path;
}

sub shared_cache_path {
    my ($path) = @_;
    return 0 unless $path =~ m{^/(?:usr/lib/|System/Library/)};
    return $cached{$path} if exists $cached{$path};
    # System libraries in the shared cache often have no filesystem entry.
    open my $in, '-|', '/usr/bin/dyld_info', '-uuid', $path or die "dyld_info: $!\n";
    my $uuid = grep { /^\s*[a-f0-9-]{36}\s*$/i } <$in>;
    my $ok = close $in;
    return $cached{$path} = $ok && $uuid;
}

sub resolve_load {
    my ($name, $loader, $paths) = @_;
    my @candidates;
    if ($name =~ m{^\@rpath/(.+)$}) {
        my $leaf = $1;
        @candidates = map { "$_/$leaf" } @$paths;
    } else {
        @candidates = (expand_path($name, $loader));
    }
    for my $candidate (@candidates) {
        next unless $candidate =~ m{^/};
        return abs_path($candidate) if -f $candidate;
        return $candidate if shared_cache_path($candidate);
    }
    return;
}

sub classify {
    my ($path) = @_;
    if ($path =~ m{^\Q$modules\E/([^/]+)/}) {
        my $owner = $1;
        unless ($selected{"$modules/$owner"}) {
            warn "$path belongs to an unselected module ($owner)\n";
            ++$findings;
        }
        return ('module', $owner);
    }
    return ('base', '-') if index($path, "$base/") == 0;
    return ('vendor', '-') if defined $vendor && index($path, "$vendor/") == 0;
    return ('system', '-');
}

sub walk {
    my ($path, $inherited) = @_;
    return if $visited{$path}++;
    return if $cached{$path};
    my $image = image_info($path);
    my $dir = dirname($path);
    my @paths = (map { expand_path($_, $dir) } @{$image->{paths}});
    push @paths, @$inherited;
    for my $entry (@{$image->{loads}}) {
        my ($name, $weak) = @$entry;
        my $resolved = resolve_load($name, $dir, \@paths);
        unless (defined $resolved) {
            next if $weak;
            print STDERR "Missing $name required by $path\n";
            ++$findings;
            next;
        }
        if ($mode eq 'inspect') {
            print join("\t", classify($resolved), $resolved, $name, $path), "\n";
        }
        walk($resolved, \@paths);
    }
}

sub collect_exports {
    my ($path) = @_;
    return if $export_images{$path}++;
    my @options = $cached{$path} ? () : ('-arch', $arch);
    push @options, '-exports';
    # Cache images can re-export their entire sublibraries, including libc.
    push @options, '-linked_dylibs' if $cached{$path};
    my @reexports;
    for (lines('/usr/bin/dyld_info', @options, $path)) {
        $exports{$1} = 1 if /^\s*(?:0x[0-9a-f]+|\[re-export\])\s+(\S+)/i;
        push @reexports, $1 if /^\s*re-export\s+(\/\S+)\s*$/;
    }
    for my $child (@reexports) {
        shared_cache_path($child);
        collect_exports($child);
    }
    return;
}

sub main {
    my @args = @_;
    $mode = shift @args // '';
    pod2usage(0) if $mode eq '--help' || $mode eq '-h';
    my (@objects, @providers, @selections);
    GetOptionsFromArray(\@args, 'object=s@' => \@objects, 'provider=s@' => \@providers,
        'base=s' => \$base, 'modules=s' => \$modules, 'vendor=s' => \$vendor,
        'select=s@' => \@selections) && !@args && @objects
        or die "Expected buildid, undefined or inspect with --object FILE\n";
    if ($mode eq 'buildid') {
        for my $object (@objects) {
            print join("\t", image_info($object)->{id} // 'none', $object), "\n";
        }
        return 0;
    }
    if ($mode eq 'inspect') {
        for ($base, $modules) {
            defined && -d or die "inspect needs installed base and modules directories\n";
            $_ = abs_path($_);
        }
        $vendor = abs_path($vendor) if defined $vendor && -d $vendor;
        $executable = dirname(abs_path($objects[0]));
        for (@selections) {
            my (undef, $dir) = split /=/, $_, 2;
            defined $dir && -d $dir or die "Invalid module selection $_\n";
            $selected{abs_path($dir)} = 1;
        }
        for my $var (qw(DYLD_LIBRARY_PATH DYLD_FRAMEWORK_PATH DYLD_INSERT_LIBRARIES
                DYLD_FALLBACK_LIBRARY_PATH DYLD_FALLBACK_FRAMEWORK_PATH
                DYLD_VERSIONED_LIBRARY_PATH DYLD_VERSIONED_FRAMEWORK_PATH DYLD_ROOT_PATH
                DYLD_IMAGE_SUFFIX)) {
            die "Unset $var before inspecting the installed IOC\n" if length($ENV{$var} // '');
        }
    } elsif ($mode ne 'undefined') {
        die "Unknown Mach-O inspection mode '$mode'\n";
    }
    for my $object (@objects, @providers) {
        -f $object or die "Missing object $object\n";
        walk(abs_path($object), []);
    }
    if ($mode eq 'undefined') {
        collect_exports($_) for keys %visited;
        for my $object (@objects) {
            for (lines('/usr/bin/dyld_info', '-arch', $arch, '-imports', $object)) {
                next unless /^\s*0x[0-9a-f]+\s+(\S+)\s+\(from /i;
                my $symbol = $1;
                # dyld_info appends the bind addend to the imported name.
                $symbol =~ s/[+-]0x[0-9a-f]+$//i;
                next if /weak-import/ || $exports{$symbol};
                print "undefined $symbol $object\n";
                ++$findings;
            }
        }
    }
    return $findings ? 1 : 0;
}

my $result = eval { main(@ARGV) };
if (!defined $result) {
    warn $@;
    exit 2;
}
exit $result;

=head1 SYNOPSIS

iocsh_macho.pl buildid --object FILE ...

iocsh_macho.pl undefined --object FILE ... [--provider FILE ...]

iocsh_macho.pl inspect --base DIR --modules DIR [--vendor DIR]
    --select NAME=DIR ... --object EXECUTABLE [--object LIBRARY ...]

=head1 DESCRIPTION

Reads the native Mach-O slice. Build identifiers are the LC_UUID bytes in
lowercase hexadecimal. Inspection reports dependencies in the tab-separated
format consumed by the IOC loader. Undefined-symbol checks include the
declared providers and exports from system libraries in the dyld cache.
Returns 0 on success, 1 for findings and 2 when inspection cannot run.

=cut
