#!/usr/bin/env perl
use strict;
use warnings;
use Cwd qw(abs_path);
use File::Glob qw(bsd_glob GLOB_QUOTE);
use File::Temp qw(tempdir);
use Getopt::Long qw(GetOptions);
use IO::Select;
use IO::Socket::INET;
use Pod::Usage qw(pod2usage);
use POSIX qw(WNOHANG);
use Time::HiRes qw(sleep);

sub read_value {
    my ($bin, $pv) = @_;
    open my $pipe, '-|', "$bin/caget", '-w', '1', '-t', $pv
        or die "Cannot run caget: $!\n";
    my $value = <$pipe>;
    return unless close $pipe;
    return unless defined $value && $value =~ /^(\d+)\s*$/;
    return 0 + $1;
}

sub verify {
    my ($bin, $prefix) = @_;
    my $counter = "$prefix:ArrayCounter_RBV";
    my $before;
    for (1 .. 10) {
        $before = read_value($bin, $counter);
        last if defined $before;
    }
    defined $before or die "$counter unavailable\n";
    for my $setting (['ImageMode', 'Single'], ['Acquire', 1]) {
        system { "$bin/caput" } "$bin/caput", '-w', '2', "$prefix:$setting->[0]", $setting->[1];
        $? == 0 or die "caput $setting->[0] failed ($?)\n";
    }
    for (1 .. 25) {
        my $after = read_value($bin, $counter);
        if (defined $after && $after > $before) {
            print "$counter increased from $before to $after\n";
            return;
        }
        sleep 0.2;
    }
    die "No frame acquired\n";
}

sub main {
    my $help;
    GetOptions('help' => \$help) or pod2usage(2);
    pod2usage(0) if $help;
    @ARGV == 1 or pod2usage(2);
    my $root = abs_path($ARGV[0]);
    defined $root && -d "$root/base" or die "Missing installed Base under $ARGV[0]\n";
    my @iocs = grep { -f && -x } bsd_glob("\Q$root\E/base/bin/darwin-*/softIoc", GLOB_QUOTE);
    @iocs == 1 or die "Expected one Darwin softIoc under $root/base/bin\n";
    my ($arch) = $iocs[0] =~ m{/bin/([^/]+)/softIoc$};
    my $modules = "$root/modules";
    my $prefix = "SMOKE$$:cam";
    my $dir = tempdir('darwin-ioc-XXXXXXXX', TMPDIR => 1, CLEANUP => 0);
    print "IOC log $dir/ioc.log\n";
    my $port = 20000 + $$ % 20000;
    my $peer = IO::Socket::INET->new(LocalAddr => '127.0.0.1', LocalPort => 0,
        Proto => 'tcp', Listen => 1) or die "PSC loopback listener: $!\n";
    my $psc_port = $peer->sockport;
    @ENV{qw(EPICS_CAS_INTF_ADDR_LIST EPICS_CA_ADDR_LIST EPICS_CAS_BEACON_ADDR_LIST)} = ('127.0.0.1') x 3;
    @ENV{qw(EPICS_CA_AUTO_ADDR_LIST EPICS_CAS_AUTO_BEACON_ADDR_LIST)} = ('NO', 'NO');
    $ENV{EPICS_CA_SERVER_PORT} = $port;
    $ENV{EPICS_DB_INCLUDE_PATH} = "$modules/ADCore/db:$modules/asyn/db:$modules/ADSimDetector/db";
    my @entries = (
        [pscdrv => 'pscCore pscUDPFast', 'pscCore pscUDPFast'],
        [asyn => 'asyn', 'asyn'],
        [busy => 'busy', 'busySupport'],
        [ADCore => 'ADBase', 'ADSupport'],
        [ADGenICam => 'ADGenICam', 'ADGenICamSupport'],
        [ADSimDetector => 'simDetector', 'simDetectorSupport'],
    );
    my @commands = ('on error halt');
    my $includes = join ':', "$root/base/dbd", map { "$modules/$_->[0]/dbd" } @entries;
    for my $entry (@entries) {
        my ($module, $libs, $dbds) = @$entry;
        push @commands, map { qq{dlload("$modules/$module/lib/$arch/lib$_.dylib")} } split ' ', $libs;
        push @commands, map { qq{dbLoadDatabase("$modules/$module/dbd/$_.dbd","$includes","")} } split ' ', $dbds;
    }
    push @commands, 'registerAllRecordDeviceDrivers(pdbbase)',
        'help createPSCUDPFast', 'help genicamShowFeature',
        qq{createPSC("TESTPSC","127.0.0.1",$psc_port,0)}, 'setPSCSendBlockSize("TESTPSC",1,16)',
        'simDetectorConfig("SIM",32,32,1,0,0)',
        qq{dbLoadRecords("$modules/ADSimDetector/db/simDetector.template","P=SMOKE$$:,R=cam:,PORT=SIM,ADDR=0,TIMEOUT=1")},
        'iocInit';
    open my $startup, '>', "$dir/st.cmd" or die "open $dir/st.cmd: $!\n";
    print {$startup} join("\n", @commands), "\n" or die "write $dir/st.cmd: $!\n";
    close $startup or die "close $dir/st.cmd: $!\n";
    my $pid = fork();
    defined $pid or die "fork: $!\n";
    if (!$pid) {
        open STDOUT, '>', "$dir/ioc.log" or die "open $dir/ioc.log: $!\n";
        open STDERR, '>&', \*STDOUT or die "dup stdout: $!\n";
        exec { $iocs[0] } $iocs[0], '-S', "$dir/st.cmd" or die "exec $iocs[0]: $!\n";
    }
    my $ok = eval {
        local $SIG{INT} = local $SIG{TERM} = sub { die "Interrupted\n" };
        verify("$root/base/bin/$arch", $prefix);
        IO::Select->new($peer)->can_read(3) or die "PSC connection timed out\n";
        my $connection = $peer->accept or die "PSC accept: $!\n";
        print "PSC connected to the loopback peer\n";
        1;
    };
    my $error = $@;
    kill 'TERM', $pid;
    for (1 .. 20) {
        last if waitpid($pid, WNOHANG) != 0;
        sleep 0.1;
    }
    if (waitpid($pid, WNOHANG) == 0) {
        kill 'KILL', $pid;
        waitpid($pid, 0);
    }
    die $error unless $ok;
    return 0;
}

my $status = eval { main() };
if (!defined $status) {
    print STDERR $@;
    $status = 1;
}
exit $status;

=head1 SYNOPSIS

perl tools/check-darwin-ioc.pl [--help] INSTALLED_TREE

Loads installed drivers and acquires a simulated frame over loopback Channel
Access. Prints the retained IOC log path. Returns 0 on success, 1 on runtime
failure, and 2 for invalid arguments.

=cut
