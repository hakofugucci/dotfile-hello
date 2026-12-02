use strict; use warnings;
my %m = ('Ook. Ook?' => '>', 'Ook? Ook.' => '<', 'Ook. Ook.' => '+', 'Ook! Ook!' => '-',
         'Ook! Ook.' => '.', 'Ook. Ook!' => ',', 'Ook! Ook?' => '[', 'Ook? Ook!' => ']');
my $t = do { local $/; <> };
my @w = $t =~ /Ook[.!?]/g;
print $m{"$w[$_] $w[$_ + 1]"} // '' for grep { !($_ % 2) } 0 .. $#w;
