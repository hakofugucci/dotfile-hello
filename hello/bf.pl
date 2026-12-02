use strict; use warnings;
my $p = do { local $/; <> };
$p =~ s/[^-+<>.,\[\]]//g;
my @c = (0) x 30000; my $i = 0; my %j; my @s;
for my $k (0 .. length($p) - 1) {
  my $ch = substr($p, $k, 1);
  if ($ch eq '[') { push @s, $k }
  elsif ($ch eq ']') { my $o = pop @s; $j{$o} = $k; $j{$k} = $o }
}
my ($pc, $n) = (0, length $p);
while ($pc < $n) {
  my $ch = substr($p, $pc, 1);
  if    ($ch eq '>') { $i++ }
  elsif ($ch eq '<') { $i-- }
  elsif ($ch eq '+') { $c[$i] = ($c[$i] + 1) % 256 }
  elsif ($ch eq '-') { $c[$i] = ($c[$i] - 1) % 256 }
  elsif ($ch eq '.') { print chr $c[$i] }
  elsif ($ch eq '[') { $pc = $j{$pc} if !$c[$i] }
  elsif ($ch eq ']') { $pc = $j{$pc} if  $c[$i] }
  $pc++;
}
