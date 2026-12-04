use strict; use warnings;
my ($W, $H) = (80, 25);
my @g = map { [ (' ') x $W ] } 1 .. $H;
my $row = 0;
while (my $line = <>) {
  chomp $line; last if $row >= $H;
  my @c = split //, $line;
  $g[$row][$_] = $c[$_] for 0 .. ($#c < $W - 1 ? $#c : $W - 1);
  $row++;
}
my ($x, $y, $dx, $dy, $str, @s) = (0, 0, 1, 0, 0);
sub pp { @s ? pop @s : 0 }
for (my $n = 0; $n < 5_000_000; $n++) {
  my $c = $g[$y][$x];
  if ($str) { if ($c eq '"') { $str = 0 } else { push @s, ord $c } }
  elsif ($c eq ' ') { }
  elsif ($c eq '"') { $str = 1 }
  elsif ($c =~ /^[0-9]$/) { push @s, $c }
  elsif ($c eq '+') { my $b = pp(); my $a = pp(); push @s, $a + $b }
  elsif ($c eq '-') { my $b = pp(); my $a = pp(); push @s, $a - $b }
  elsif ($c eq '*') { my $b = pp(); my $a = pp(); push @s, $a * $b }
  elsif ($c eq '/') { my $b = pp(); my $a = pp(); push @s, $b ? int($a / $b) : 0 }
  elsif ($c eq '%') { my $b = pp(); my $a = pp(); push @s, $b ? $a % $b : 0 }
  elsif ($c eq '!') { push @s, pp() ? 0 : 1 }
  elsif ($c eq '`') { my $b = pp(); my $a = pp(); push @s, $a > $b ? 1 : 0 }
  elsif ($c eq ':') { my $a = pp(); push @s, $a, $a }
  elsif ($c eq '\\') { my $b = pp(); my $a = pp(); push @s, $b, $a }
  elsif ($c eq '$') { pp() }
  elsif ($c eq ',') { print chr pp() }
  elsif ($c eq '.') { print pp(), ' ' }
  elsif ($c eq '>') { ($dx, $dy) = (1, 0) }
  elsif ($c eq '<') { ($dx, $dy) = (-1, 0) }
  elsif ($c eq 'v') { ($dx, $dy) = (0, 1) }
  elsif ($c eq '^') { ($dx, $dy) = (0, -1) }
  elsif ($c eq '?') { my @d = ([1,0],[-1,0],[0,1],[0,-1]); ($dx, $dy) = @{ $d[int rand 4] } }
  elsif ($c eq '#') { $x = ($x + $dx) % $W; $y = ($y + $dy) % $H }
  elsif ($c eq '_') { ($dx, $dy) = pp() ? (-1, 0) : (1, 0) }
  elsif ($c eq '|') { ($dx, $dy) = pp() ? (0, -1) : (0, 1) }
  elsif ($c eq 'g') { my $b = pp(); my $a = pp(); push @s, ($a >= 0 && $a < $W && $b >= 0 && $b < $H) ? ord $g[$b][$a] : 0 }
  elsif ($c eq 'p') { my $b = pp(); my $a = pp(); my $v = pp(); $g[$b][$a] = chr($v & 255) if $a >= 0 && $a < $W && $b >= 0 && $b < $H }
  elsif ($c eq '&') { my $l = <STDIN>; push @s, defined $l ? int($l) : 0 }
  elsif ($c eq '~') { my $ch = getc(STDIN); push @s, defined $ch ? ord $ch : -1 }
  elsif ($c eq '@') { last }
  else { die "unknown command '$c' at ($x,$y)\n" }
  $x = ($x + $dx) % $W; $y = ($y + $dy) % $H;
}
