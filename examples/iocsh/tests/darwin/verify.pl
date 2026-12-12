#!/usr/bin/env perl
use strict;
use warnings;
use Cwd qw(abs_path);
use File::Basename qw(basename);
use File::Glob qw(bsd_glob GLOB_QUOTE);
use File::Path qw(make_path);
use File::Temp qw(tempdir);
use IO::Handle;
use POSIX qw(WNOHANG);
use Time::HiRes qw(sleep time);

my ($case) = @ARGV;
my ($tree, $repo, $out, $arch) = @ENV{qw(IOCSH_TEST_TREE IOCSH_TEST_REPO IOCSH_TEST_OUT EPICS_HOST_ARCH)};
my $source = $ENV{IOCSH_TEST_SRC} || $repo;
my $dir = tempdir("$case-XXXXXXXX", DIR => $out);
my $work = "$out/copies";
my $versions = "$work/versions";
my $example = "$repo/examples/iocsh/busy";
my $module = 'pcas';
my $seq = 0;
my $checks = 0;
chdir $dir or die "$dir: $!\n";

sub read_file {
    my ($path) = @_;
    open my $fh, '<', $path or die "$path: $!\n";
    local $/;
    return <$fh> // '';
}

sub write_file {
    my ($path, @text) = @_;
    open my $fh, '>', $path or die "$path: $!\n";
    print {$fh} @text or die "$path: $!\n";
    close $fh or die "$path: $!\n";
    return $path;
}

sub check {
    my ($name, $condition) = @_;
    die "FAIL  $name\n" unless $condition;
    print "OK    $name\n";
    ++$checks;
    return;
}

sub capture {
    my (@command) = @_;
    my $pid = open(my $pipe, '-|');
    defined $pid or die "fork: $!\n";
    if (!$pid) {
        open STDERR, '>&', \*STDOUT or POSIX::_exit(126);
        open STDIN, '<', '/dev/null' or POSIX::_exit(126);
        exec { $command[0] } @command or POSIX::_exit(127);
    }
    local $/;
    my $text = <$pipe> // '';
    close $pipe;
    my $status = $?;
    return ($status & 127 ? 128 + ($status & 127) : $status >> 8, $text);
}

sub run {
    my (@command) = @_;
    my ($code, $text) = capture(@command);
    die "@command exited $code\n$text\n" if $code;
    return $text;
}

sub loader { return "$tree/base/bin/$arch/iocsh.bash"; }
sub startup {
    return write_file("$dir/start-" . ++$seq . '.cmd', join("\n", @_, 'iocInit()', ''));
}

sub show {
    my ($st) = @_;
    return run(loader(), '-e', $tree, '-n', $st);
}

sub ioc {
    my ($st, $test) = @_;
    my $log = "$dir/ioc-" . ++$seq . '.log';
    pipe(my $input, my $commands) or die "pipe: $!\n";
    my $pid = fork();
    defined $pid or die "fork: $!\n";
    if (!$pid) {
        close $commands;
        open STDIN, '<&', $input or POSIX::_exit(126);
        open STDOUT, '>', $log or POSIX::_exit(126);
        open STDERR, '>&', \*STDOUT or POSIX::_exit(126);
        exec { loader() } loader(), '-e', $tree, '-v', $st or POSIX::_exit(127);
    }
    close $input;
    $commands->autoflush(1);
    local $SIG{PIPE} = 'IGNORE';
    my $done = eval {
        local $SIG{INT} = local $SIG{TERM} = sub { die "Interrupted\n" };
        my $deadline = time + 180;
        until (-f $log && read_file($log) =~ /iocRun: All initialization complete/) {
            die "IOC exited before iocInit: $log\n" if waitpid($pid, WNOHANG) == $pid;
            die "IOC startup timed out: $log\n" if time > $deadline;
            sleep 0.2;
        }
        my $maps = run('/usr/sbin/lsof', '-nP', '-a', '-p', $pid, '-d', 'txt', '-Fn');
        $test->($maps, $commands, $pid);
        print {$commands} "exit\n" or die "IOC stdin: $!\n";
        close $commands or die "IOC stdin: $!\n";
        $deadline = time + 15;
        while (waitpid($pid, WNOHANG) == 0) {
            die "IOC exit timed out: $log\n" if time > $deadline;
            sleep 0.1;
        }
        check('IOC exits cleanly', $? == 0);
        1;
    };
    if (!$done) {
        my $error = $@;
        if (waitpid($pid, WNOHANG) == 0) {
            kill 'KILL', $pid;
            waitpid($pid, 0);
        }
        die "$error See $log\n";
    }
    return read_file($log);
}

sub version {
    my ($name) = @_;
    my $path = abs_path("$tree/modules/$name") or die "Missing $name\n";
    return substr(basename($path), length($name) + 1);
}

sub mapped {
    my ($maps, $library) = @_;
    my $path = abs_path($library) or die "Missing library $library\n";
    check("mapped $path", $maps =~ /^n\Q$path\E$/m);
    return;
}

sub mapped_selection {
    my ($st) = @_;
    my $plan = show($st);
    my @libs = $plan =~ /^dlload\("([^"]+)"\)/mg;
    check('startup selects module libraries', scalar @libs);
    return ioc($st, sub {
        my ($maps) = @_;
        mapped($maps, $_) for @libs;
    });
}

sub busy {
    chdir $example or die "$example: $!\n";
    return ioc("$example/st.cmd", sub {
        my ($maps) = @_;
        mapped($maps, "$tree/modules/busy/lib/$arch/libbusy.dylib");
        check('initial CA value is Idle', run('caget', '-w', '3', '-t', 'LOADER:Run') eq "Idle\n");
        for my $value ('Busy', 'Idle') {
            run('caput', '-w', '3', 'LOADER:Run', $value eq 'Busy' ? 1 : 0);
            check("CA reads $value", run('caget', '-w', '3', '-t', 'LOADER:Run') eq "$value\n");
        }
    });
}

sub directives {
    my $ver = version($module);
    my $expected;
    for my $keyword (qw(m mod module)) {
        for my $form ("$keyword $module", qq{$keyword "$module"}, qq{$keyword("$module")},
                "$keyword $module $ver", qq{$keyword "$module" "$ver"}, qq{$keyword("$module", "$ver")}) {
            my $plan = show(startup($form));
            $plan =~ s/^# iocsh.bash:.*\n//mg;
            $expected //= $plan;
            check("$form selects the same version", $plan eq $expected && $plan =~ /^# pcas \Q$ver\E/m);
        }
    }
    my $mixed = startup('# module missing', "m $module", qq{mod("$module", "$ver")}, 'module feed-core',
        'epicsEnvSet("TEST_DIRECTIVE","seen")');
    my @loads = show($mixed) =~ /^dlload\(.*libcas\.dylib/mg;
    check('duplicate request loads libcas once', @loads == 1);
    mapped_selection($mixed);
    return;
}

sub graph {
    my @applications = qw(StreamDevice seq pcas QPC pyDevSup);
    my $plan = show(startup(map { "module $_" } @applications));
    for my $pair ([qw(calc asyn)], [qw(seq asyn)], [qw(sscan asyn)], [qw(asyn StreamDevice)]) {
        my ($dependency, $consumer) = @$pair;
        check("$dependency precedes $consumer", $plan =~ /^# \Q$dependency\E .*?^# \Q$consumer\E /ms);
    }
    for my $name (qw(QPC pyDevSup)) {
        check("$name supplies data only", $plan =~ /^# \Q$name\E /m && $plan !~ /^(dlload|dbLoadDatabase).*\/\Q$name\E-/m);
    }
    my @links = grep { -l $_ } bsd_glob("\Q$tree\E/modules/*", GLOB_QUOTE);
    check('32 pinned Darwin module aliases', @links == 32);
    mapped_selection(startup(map { 'module ' . basename($_) } @links));
    return;
}

sub copy_tree {
    my ($target) = @_;
    make_path($work);
    run('/bin/cp', '-cR', $tree, $target);
    return $target;
}

sub relocate {
    my $original = $tree;
    my $from = copy_tree("$work/before-move");
    $tree = "$work/relocated tree [01]";
    rename($from, $tree) or die "move $from to $tree: $!\n";
    my $plan = show("$example/st.cmd");
    check('generated paths name the relocated tree', index($plan, "$tree/modules/busy-") >= 0);
    busy();
    graph();
    my $st = startup('module opcua');
    ioc($st, sub {
        my ($maps) = @_;
        mapped($maps, "$tree/modules/opcua/lib/$arch/libopcua.dylib");
        mapped($maps, "$tree/vendor/lib/libopen62541.dylib");
        check('no images from original installation', $maps !~ /^n\Q$original\E\//m);
    });
    rename("$tree/vendor", "$work/vendor.saved") or die "move vendor: $!\n";
    my ($code, $log) = capture($^X, "$source/tools/check-darwin-deps.pl", $tree);
    check('dependency check rejects missing vendor', $code == 2 && $log =~ /unresolved dependency \@rpath\/libopen62541/);
    ($code, $log) = capture(loader(), '-e', $tree, '-n', $st);
    check('loader refuses missing open62541', $code == 78 && $log =~ /libopen62541/);
    rename("$work/vendor.saved", "$tree/vendor") or die "restore vendor: $!\n";
    my $lib = abs_path("$tree/vendor/lib/libopen62541.dylib");
    truncate($lib, 0) or die "truncate $lib: $!\n";
    ($code, $log) = capture($^X, "$source/tools/check-darwin-deps.pl", $tree);
    check('dependency check rejects an empty vendor dylib', $code == 2 && $log =~ /missing \S+ Mach-O header/);
    return;
}

sub build_version {
    my $build = "$work/pcas-build";
    make_path($work, $build);
    copy_tree($versions);
    for my $item (qw(Makefile configure tools site-template patch)) {
        run('/bin/cp', '-R', "$repo/$item", $build);
    }
    write_file("$build/configure/CONFIG_SITE.local", "INSTALL_LOCATION:=$work\n");
    run('git', 'clone', '--local', '--no-hardlinks', '--branch', 'v4.13.3', "$repo/pcas-src", "$build/pcas-src");
    for my $goal (qw(conf.release.modules conf.pcas build.pcas)) {
        my $log = run('make', '-C', $build, "INSTALL_LOCATION_EPICS=$versions",
            'SRC_VER_PCAS=4.13.3', 'SRC_TAG_PCAS=tags/v4.13.3', $goal);
        write_file("$dir/$goal.log", $log);
    }
    $tree = $versions;
    my $st = startup('module pcas 4.13.3');
    my ($original) = read_file("$tree/modules/pcas/cfg/build-record") =~ /^source=(\w+)$/m;
    my ($second) = read_file("$tree/modules/pcas-4.13.3/cfg/build-record") =~ /^source=(\w+)$/m;
    my $commit = run('git', '-C', "$build/pcas-src", 'rev-parse', 'HEAD');
    chomp $commit;
    check('second build records the distinct checked-out revision', defined $original && defined $second &&
        $second eq $commit && $second ne $original);
    mapped_selection($st);
    return;
}

sub publish {
    my ($ver) = @_;
    return capture('make', '-C', "$work/pcas-build", "INSTALL_LOCATION_EPICS=$versions",
        "SRC_VER_PCAS=$ver", 'SRC_TAG_PCAS=tags/v4.13.3', 'symlink.pcas');
}

sub resolved {
    build_version() unless -f "$versions/modules/pcas-4.13.3/cfg/build-record";
    $tree = $versions;
    my $old = version('pcas');
    my $st = startup('module pcas');
    ioc($st, sub {
        my (undef, undef, $pid) = @_;
        my ($status, $text) = publish('4.13.3');
        die $text if $status;
        check('second version published', version('pcas') eq '4.13.3');
        my $maps = run('/usr/sbin/lsof', '-nP', '-a', '-p', $pid, '-d', 'txt', '-Fn');
        mapped($maps, "$tree/modules/pcas-$old/lib/$arch/libcas.dylib");
    });
    check('new invocation selects published version', show($st) =~ /^# pcas 4\.13\.3/m);
    mapped_selection($st);
    return;
}

sub failures {
    for my $bad ('module pcas 9.9.9', 'module unknownModule') {
        my $st = startup($bad);
        for my $mode ([], ['-n']) {
            my ($status, $text) = capture(loader(), @$mode, $st);
            check("$bad refused before native start", $status == 78 && $text =~ /not installed|no installed default link/ &&
                $text !~ /iocRun: All initialization complete/);
        }
    }
    return;
}

sub identities {
    for my $name (qw(busy pcas opcua)) {
        my $root = "$tree/modules/$name";
        my @records = read_file("$root/cfg/build-record") =~ /^buildid=(\S+) ([0-9a-f]{32})$/mg;
        check("$name records Mach-O UUIDs", @records >= 2);
        while (@records) {
            my ($path, $id) = splice(@records, 0, 2);
            my $native = run('/usr/bin/dwarfdump', '--uuid', "$root/$path");
            $native =~ tr/-//d;
            check("$path UUID matches build record", index(lc($native), $id) >= 0);
        }
    }
    my $sample = "$dir/busy-" . version('busy');
    run('/bin/cp', '-cR', abs_path("$tree/modules/busy"), $sample);
    my @verify = ('bash', "$repo/tools/iocsh_metadata.bash", 'check', '--install', $sample, '--base', "$tree/base");
    run(@verify);
    my $lib = "$sample/lib/$arch/libbusy.dylib";
    truncate($lib, (-s $lib) - 1) or die "$lib: $!\n";
    my ($status, $text) = capture(@verify);
    check('offline metadata check rejects the shortened copy', $status && $text =~ /Installed artifact differs from the build record/);
    return;
}

sub inspect_images {
    my $st = startup(map { "module $_" } qw(asyn snmp opcua pscdrv));
    my $plan = show($st);
    check('loader verifies the recorded open62541 UUID',
        $plan =~ /^# mach-o: vendor - .*\/libopen62541[^\/]*\.dylib buildid [0-9a-f]{32}$/m);
    ioc($st, sub {
        my ($maps) = @_;
        mapped($maps, "$tree/vendor/lib/libopen62541.dylib");
        mapped($maps, "$tree/modules/pscdrv/lib/$arch/libpscCore.dylib");
    });
    return;
}

sub docs {
    my $page = read_file("$source/docs/src/tutorial/first-loader-ioc.md");
    $page =~ s/^   //mg;
    for my $file (qw(st.cmd busy.db)) {
        check("tutorial contains shipped $file", index($page, read_file("$example/$file")) >= 0);
    }
    for my $tool (qw(caget caput softIoc pvxget iocsh.bash)) {
        my $path = run('bash', '-c', 'command -v "$1"', 'bash', $tool);
        check("$tool comes from selected tree", index($path, "$tree/") == 0);
    }
    check('documented show command selects busy', show("$example/st.cmd") =~ /^# busy /m);
    return;
}

sub lifecycle {
    my $reset = 'source "$1/setEpicsEnv.bash" >/dev/null && source "$1/setEpicsEnv.bash" >/dev/null && ' .
        '[[ $(command -v iocsh.bash) == "$1/base/bin/$EPICS_HOST_ARCH/iocsh.bash" ]] && ' .
        'source "$1/resetEpicsEnv.bash" >/dev/null && [[ -z ${EPICS_BASE-} ]]';
    my $path = join ':', grep { index($_, "$tree/") != 0 } split /:/, $ENV{PATH};
    run('env', '-i', "HOME=$ENV{HOME}", "PATH=$path", 'bash', '-c', $reset, 'bash', $tree);
    check('clean shell selects twice and resets', 1);
    my $st = startup('module pcas');
    my $log = ioc($st, sub {
        my ($maps, $commands) = @_;
        check('loader PID runs native softIocPVX', $maps =~ m{^n.*?/softIocPVX$}m);
        print {$commands} "epicsEnvShow PCAS\n" or die "IOC stdin: $!\n";
    });
    check('interactive command reports selected module', $log =~ m{PCAS=\Q$tree\E/modules/pcas-});
    return;
}

sub make_rules {
    build_version() unless -f "$versions/modules/pcas-4.13.3/cfg/build-record";
    $tree = $versions;
    my $conf = "$tree/modules/pcas-4.13.3/cfg/iocsh.conf";
    rename($conf, "$conf.saved") or die "$conf: $!\n";
    my ($failed, $diagnostic) = publish('4.13.3');
    rename("$conf.saved", $conf) or die "$conf: $!\n";
    check('installation without metadata is not published', $failed && !-l "$tree/modules/pcas");
    my ($code, $text) = publish('4.13.3');
    check('installed version can be published', $code == 0 && version('pcas') eq '4.13.3');
    return;
}

my %cases = (
    verify_directives => \&directives, verify_dependency_graph => \&graph,
    verify_minimal_example => \&busy, verify_relocated_tree => \&relocate,
    verify_multiple_versions => \&build_version, verify_resolved_paths => \&resolved,
    verify_failure_diagnostics => \&failures, verify_build_ids => \&identities,
    verify_elf_inspection => \&inspect_images, verify_docs_and_tools => \&docs,
    verify_shell_lifecycle => \&lifecycle, verify_make_rules => \&make_rules,
);
my $ok = eval { $cases{$case}->(); 1 };
warn $@ unless $ok;
printf "SUMMARY ok=%d fail=%d\n", $checks, $ok ? 0 : 1;
exit($ok ? 0 : 1);
