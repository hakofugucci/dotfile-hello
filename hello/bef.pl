use strict; use warnings;
my @g = map { chomp; $_ } <>;
my ($x, $y, $dx, $dy, $str, @s) = (0, 0, 1, 0, 0);
sub cell { my ($cx, $cy) = @_; return ' ' if $cy < 0 || $cy > $#g; my $c = substr($g[$cy], $cx, 1); (defined $c && length $c) ? $c : ' ' }
sub pp { @s ? pop @s : 0 }
for (my $n = 0; $n < 1_000_000; $n++) {
  my $c = cell($x, $y);
  if ($str) { if ($c eq '"') { $str = 0 } else { push @s, ord $c } }
  elsif ($c eq '"') { $str = 1 }
  elsif ($c =~ /^[0-9]$/) { push @s, $c }
  elsif ($c eq '+') { my $b = pp(); my $a = pp(); push @s, $a + $b }
  elsif ($c eq '-') { my $b = pp(); my $a = pp(); push @s, $a - $b }
  elsif ($c eq '*') { my $b = pp(); my $a = pp(); push @s, $a * $b }
  elsif ($c eq ':') { my $a = pp(); push @s, $a, $a }
  elsif ($c eq '\\') { my $b = pp(); my $a = pp(); push @s, $b, $a }
  elsif ($c eq '$') { pp() }
  elsif ($c eq ',') { print chr pp() }
  elsif ($c eq '.') { print pp(), ' ' }
  elsif ($c eq '>') { ($dx, $dy) = (1, 0) }
  elsif ($c eq '<') { ($dx, $dy) = (-1, 0) }
  elsif ($c eq 'v') { ($dx, $dy) = (0, 1) }
  elsif ($c eq '^') { ($dx, $dy) = (0, -1) }
  elsif ($c eq '#') { $x += $dx; $y += $dy }
  elsif ($c eq '_') { ($dx, $dy) = pp() ? (-1, 0) : (1, 0) }
  elsif ($c eq '|') { ($dx, $dy) = pp() ? (0, -1) : (0, 1) }
  elsif ($c eq '@') { last }
  $x += $dx; $y += $dy;
}
