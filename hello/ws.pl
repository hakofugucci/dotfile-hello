use strict; use warnings;
my $p = do { local $/; <> };
$p =~ s/[^ \t\n]//g;
my ($i, @s) = (0);
sub num {
  my $sign = substr($p, $i++, 1); my $n = 0;
  while (substr($p, $i, 1) ne "\n") { $n = $n * 2 + (substr($p, $i++, 1) eq "\t" ? 1 : 0) }
  $i++;
  return $sign eq "\t" ? -$n : $n;
}
while ($i < length $p) {
  my $a = substr($p, $i++, 1);
  if ($a eq ' ') {
    my $b = substr($p, $i++, 1);
    die "unsupported\n" unless $b eq ' ';
    push @s, num();
  } elsif ($a eq "\t" && substr($p, $i, 3) eq "\n  ") {
    $i += 3; print chr pop @s;
  } elsif ($a eq "\n" && substr($p, $i, 2) eq "\n\n") {
    last;
  } else { die "unsupported\n" }
}
