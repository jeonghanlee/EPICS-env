#!/usr/bin/env perl
use strict;
use warnings;
use Cwd qw(abs_path);
use File::Basename qw(basename dirname);
use File::Glob qw(bsd_glob GLOB_QUOTE);
use Getopt::Long qw(GetOptions);
use Pod::Usage qw(pod2usage);
use POSIX qw(uname);

my $arch = (uname())[4];

sub inspect_object {
    my ($root, $file, $names) = @_;
    open my $pipe, '-|', '/usr/bin/otool', '-arch', $arch, '-hv', '-l', $file or die "otool $file: $!\n";
    my (@rpaths, @loads, @errors, $command);
    my ($filetype, $install_name);
    while (<$pipe>) {
        $filetype = $1 if /^\s*MH_MAGIC(?:_64)?\s+\S+\s+\S+\s+\S+\s+(\w+)/;
        $command = $1 if /^\s*cmd (LC_\w+)/;
        next unless /^\s*(?:path|name) (.*) \(offset \d+\)$/;
        my $value = $1;
        if ($command eq 'LC_RPATH') {
            push @rpaths, $value;
            push @errors, "absolute tree rpath $value" if index("$value/", "$root/") == 0;
        } elsif ($command eq 'LC_ID_DYLIB') {
            $install_name = $value;
            my ($leaf) = $value =~ m{^\@rpath/([^/]+)$};
            my $target = defined $leaf ? abs_path(dirname($file) . "/$leaf") : undef;
            push @errors, "install name $value" unless defined $target && $target eq $file;
        } elsif ($command =~ /^LC_(?:LOAD(?:_WEAK)?|REEXPORT|LOAD_UPWARD)_DYLIB$/) {
            push @loads, [$value, $command eq 'LC_LOAD_WEAK_DYLIB']
                if $names->{basename($value)} || $value =~ m{^\@rpath/} || index($value, "$root/") == 0;
        }
    }
    close $pipe or die "otool failed for $file ($?)\n";
    if (!defined $filetype) {
        push @errors, "missing $arch Mach-O header";
    } elsif ($file =~ /\.dylib$/ && ($filetype ne 'DYLIB' || !defined $install_name)) {
        push @errors, 'expected a Mach-O dylib with an install name';
    }
    for my $entry (@loads) {
        my ($load, $weak) = @$entry;
        unless ($load =~ m{^\@rpath/(.+)$}) {
            push @errors, "tree dependency $load";
            next;
        }
        my $name = $1;
        my $found = 0;
        for my $path (@rpaths) {
            my $dir = $path;
            $dir =~ s{^\@loader_path(?=/|$)}{dirname($file)}e;
            next unless $dir =~ m{^/};
            my $candidate = "$dir/$name";
            next unless -f $candidate;
            my $resolved = abs_path($candidate);
            if ($names->{basename($load)} && defined $resolved && index($resolved, "$root/") != 0) {
                push @errors, "tree dependency $load resolves outside installation: $resolved";
            }
            $found = 1;
            last;
        }
        push @errors, "unresolved dependency $load" unless $found || $weak;
    }
    print STDERR "$file: $_\n" for @errors;
    return scalar @errors;
}

sub main {
    my ($help, $report);
    GetOptions('help' => \$help, 'report-only' => \$report) or pod2usage(2);
    pod2usage(0) if $help;
    @ARGV == 1 or pod2usage(2);
    my $root = abs_path($ARGV[0]);
    defined $root && -d "$root/base" or die "Missing installed Base under $ARGV[0]\n";
    my (%names, %files);
    for my $pattern (qw(base/lib/darwin-* modules/*/lib/darwin-* vendor/lib)) {
        for my $library (bsd_glob("\Q$root\E/$pattern/*.dylib", GLOB_QUOTE)) {
            my $file = abs_path($library);
            defined $file && -f $file or die "Broken library link $library\n";
            $names{basename($library)} = $files{$file} = 1;
        }
    }
    keys %files or die "No Darwin libraries under $root\n";
    for my $bundle (bsd_glob("\Q$root\E/modules/*/python*/darwin-*/devsup/*.so", GLOB_QUOTE)) {
        $files{abs_path($bundle)} = 1;
    }
    for my $pattern (qw(base/bin/darwin-* modules/*/bin/darwin-* vendor/bin)) {
        for my $binary (bsd_glob("\Q$root\E/$pattern/*", GLOB_QUOTE)) {
            next unless -f $binary && -x _;
            open my $in, '<:raw', $binary or die "open $binary: $!\n";
            defined read($in, my $magic, 4) or die "read $binary: $!\n";
            close $in or die "close $binary: $!\n";
            next unless unpack('H*', $magic) =~ /^(?:cffaedfe|feedfacf|cafebabe|cafebabf)$/;
            $files{abs_path($binary)} = 1;
        }
    }
    my $errors = 0;
    $errors += inspect_object($root, $_, \%names) for sort keys %files;
    printf "%d Mach-O files checked, %d findings\n", scalar(keys %files), $errors;
    return $errors && !$report ? 2 : 0;
}

my $status = eval { main() };
if (!defined $status) {
    print STDERR $@;
    $status = 2;
}
exit $status;

=head1 SYNOPSIS

perl tools/check-darwin-deps.pl [--report-only] INSTALLED_TREE

Checks install names and runtime search paths for tree-local dependencies
of installed Darwin executables and dylibs. Returns 0 on success and 2 on
failure. Report-only mode prints link findings and returns 0.

=cut
