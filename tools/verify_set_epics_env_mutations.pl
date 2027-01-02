#!/usr/bin/env perl
#
#  Copyright (c) 2026 -         Jeong Han Lee
#
#  The program is free software: you can redistribute
#  it and/or modify it under the terms of the GNU General Public License
#  as published by the Free Software Foundation, either version 2 of the
#  License, or any newer version.
#
#  This program is distributed in the hope that it will be useful, but WITHOUT
#  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
#  FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License for
#  more details.
#
#  You should have received a copy of the GNU General Public License along with
#  this program. If not, see https://www.gnu.org/licenses/gpl-2.0.txt
#
# Proves that the checks of verify_set_epics_env.bash can fail. Each row of
# verify_set_epics_env_mutations.json changes one line in a copy of
# scripts/setEpicsEnv.sh or scripts/setEpicsEnv.zsh. The real test tool runs on
# that copy, and the checks that fail are compared with the row: "intended"
# names the checks that the change must break, "also" the others that read the
# same state. The unchanged scripts run first and must pass every check.
# Run it when verify_set_epics_env.bash or the table changes.
#
# Usage: verify_set_epics_env_mutations.pl
#
# The scratch directory is made under ${TMPDIR:-/tmp} and holds those of the
# test tool; it is removed when every mutation is caught and kept, with its
# path printed, otherwise.
#
# Verdicts: CAUGHT, the failed checks are those of the row; NOT CAUGHT, an
# intended check passed; INCOMPLETE, the other failed checks differ from the
# row; VOID, the test tool did not reach its end.
#
# Exit status: 0 every mutation is caught; 1 a mutation is not caught; 2 a
# mutation is incomplete or void, or the test cannot run.

use strict;
use warnings;

use Cwd ();
use File::Basename ();
use File::Path ();
use File::Temp ();
use JSON::PP ();
use POSIX ();

my $TOOLS = File::Basename::dirname(Cwd::abs_path($0));
my $SCRIPTS = File::Basename::dirname($TOOLS) . '/scripts';
my $TEST_TOOL = "$TOOLS/verify_set_epics_env.bash";
my $TABLE = "$TOOLS/verify_set_epics_env_mutations.json";
my @SCRIPT_NAMES = ('setEpicsEnv.bash', 'setEpicsEnv.sh', 'setEpicsEnv.zsh');
my $scratch;

sub read_bytes {
    my ($path) = @_;
    open(my $fh, '<:raw', $path) or die "$path: $!\n";
    my $data = do { local $/; <$fh> };
    close($fh) or die "$path: $!\n";
    return $data;
}

sub write_bytes {
    my ($path, $data) = @_;
    open(my $fh, '>:raw', $path) or die "$path: $!\n";
    print {$fh} $data or die "$path: $!\n";
    close($fh) or die "$path: $!\n";
    return;
}

# Runs the test tool on the given scripts. Returns whether it reached its
# summary, its exit status, and the names of the failed checks.
sub run_test_tool {
    my (@scripts) = @_;
    my $pid = open(my $out, '-|');
    defined $pid or die "fork: $!\n";
    if (!$pid) {
        open(STDERR, '>&', \*STDOUT) or POSIX::_exit(127);
        {
            no warnings 'exec';
            exec { 'bash' } 'bash', $TEST_TOOL, @scripts;
        }
        POSIX::_exit(127);
    }
    my $text = do { local $/; <$out> } // '';
    close($out);
    die "$TEST_TOOL: terminated by signal " . ($? & 127) . "\n" if $? & 127;
    my $status = $? >> 8;
    my %failed = map { $_ => 1 } $text =~ /^FAIL: (.+)$/mg;
    return (scalar($text =~ /^Summary: /m), $status, \%failed);
}

# Checks the form of the table and returns its rows.
sub read_table {
    my $table = JSON::PP->new->decode(read_bytes($TABLE));
    ref $table eq 'HASH' && ref $table->{mutations} eq 'ARRAY' && @{ $table->{mutations} } or die "$TABLE: no list of mutations\n";
    for my $row (@{ $table->{mutations} }) {
        ref $row eq 'HASH' or die "$TABLE: a row is no object\n";
        for my $key (qw(id file old new)) {
            defined $row->{$key} && !ref $row->{$key} or die "$TABLE: a row has no text for $key\n";
        }
        for my $key (qw(intended also)) {
            ref $row->{$key} eq 'ARRAY' or die "$TABLE: $row->{id}: $key is no list\n";
        }
        @{ $row->{intended} } or die "$TABLE: $row->{id}: no intended check\n";
        grep { $_ eq $row->{file} } @SCRIPT_NAMES or die "$TABLE: $row->{id}: unknown script $row->{file}\n";
    }
    return @{ $table->{mutations} };
}

# Returns the text of a script with the one change of a row.
sub mutate {
    my ($row, $text) = @_;
    my $count = () = $text =~ /\Q$row->{old}\E/g;
    $count == 1 or die "$row->{id}: the text to change occurs $count times in $row->{file}\n";
    $row->{old} ne $row->{new} or die "$row->{id}: the row changes nothing\n";
    $text =~ s/\Q$row->{old}\E/$row->{new}/;
    return $text;
}

# Runs the test tool on the scripts with the change of one row, prints the
# verdict with every difference from the row, and returns the verdict.
sub judge {
    my ($row) = @_;
    my %path = map { $_ => "$SCRIPTS/$_" } @SCRIPT_NAMES;
    my %expected = map { $_ => 1 } @{ $row->{intended} }, @{ $row->{also} };
    my $mutant = "$scratch/$row->{file}";

    write_bytes($mutant, mutate($row, read_bytes($path{ $row->{file} })));
    $path{ $row->{file} } = $mutant;
    my ($complete, undef, $failed) = run_test_tool(@path{@SCRIPT_NAMES});
    my @passed = grep { !$failed->{$_} } @{ $row->{intended} };
    my @differ = ((map { "passed: $_" } grep { !$failed->{$_} } sort keys %expected), (map { "not predicted: $_" } grep { !$expected{$_} } sort keys %{$failed}));
    my $verdict = !$complete ? 'VOID' : @passed ? 'NOT CAUGHT' : @differ ? 'INCOMPLETE' : 'CAUGHT';
    printf "%-10s  %s, %d failed checks\n", $verdict, $row->{id}, scalar keys %{$failed};
    print "            $_\n" for $complete ? @differ : ();
    return $verdict;
}

sub main {
    my (@arguments) = @_;
    my %count = ('CAUGHT' => 0, 'NOT CAUGHT' => 0, 'INCOMPLETE' => 0, 'VOID' => 0);

    !@arguments or die "usage: verify_set_epics_env_mutations.pl\n";
    my @rows = read_table();
    $scratch = File::Temp->newdir('verify_set_epics_env_mutations.XXXXXX', TMPDIR => 1, CLEANUP => 0)->dirname;
    $ENV{TMPDIR} = $scratch;
    my ($complete, $status, $failed) = run_test_tool(map { "$SCRIPTS/$_" } @SCRIPT_NAMES);
    $complete && $status == 0 or die "the unchanged scripts do not pass $TEST_TOOL (status $status): " . join('; ', sort keys %{$failed}) . "\n";
    print "unchanged scripts: every check passes\n";
    $count{ judge($_) }++ for @rows;
    printf "\nSummary: %d caught, %d not caught, %d incomplete, %d void\n", @count{ 'CAUGHT', 'NOT CAUGHT', 'INCOMPLETE', 'VOID' };
    return $count{'NOT CAUGHT'} ? 1 : $count{'INCOMPLETE'} + $count{'VOID'} ? 2 : 0;
}

my $status;
eval { $status = main(@ARGV); 1 } or do {
    print STDERR "verify_set_epics_env_mutations.pl: $@";
    $status = 2;
};
if (defined $scratch && $status == 0) {
    File::Path::remove_tree($scratch);
} elsif (defined $scratch) {
    print STDERR "Scratch directory kept at: $scratch\n";
}
exit $status;
