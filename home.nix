{ pkgs, lib, ... }:
let
  arnoldcJar = pkgs.fetchurl {
    url = "https://lhartikk.github.io/ArnoldC.jar";
    hash = "sha256-wmsDQtNS5pg4vH2rZzBUhO2spwIALPeT9h+BfZ3Bwx0=";
  };
  langs = [
    { name = "Node";    bin = "node";   pkg = pkgs.nodejs;         file = ./hello/hello.js;    run = f: "node ${f}"; }
    { name = "PHP";     bin = "php";    pkg = pkgs.php;            file = ./hello/hello.php;   run = f: "php ${f}"; }
    { name = "Perl";    bin = "perl";   pkg = pkgs.perl;           file = ./hello/hello.pl;    run = f: "perl ${f}"; }
    { name = "Lua";     bin = "lua";    pkg = pkgs.lua;            file = ./hello/hello.lua;   run = f: "lua ${f}"; }
    { name = "Janet";   bin = "janet";  pkg = pkgs.janet;          file = ./hello/hello.janet; run = f: "janet ${f}"; }
    { name = "C";       bin = "clang";  pkg = pkgs.clang;          file = ./hello/hello.c;     run = f: "clang ${f} -o $tmp/c >/dev/null 2>&1 && $tmp/c"; }
    { name = "Go";      bin = "go";     pkg = pkgs.go;             file = ./hello/hello.go;    run = f: "go run ${f}"; }
    { name = "Java";    bin = "java";   pkg = pkgs.jdk21_headless; file = ./hello/Hello.java;  run = f: "java ${f}"; }
    { name = "Python";  bin = "python3"; pkg = pkgs.python3;       file = ./hello/hello.py;    run = f: "python3 ${f}"; }
    { name = "Ruby";    bin = "ruby";   pkg = pkgs.ruby;           file = ./hello/hello.rb;    run = f: "ruby ${f}"; }
    { name = "Guile";   bin = "guile";  pkg = pkgs.guile;          file = ./hello/hello.scm;   run = f: "guile --no-auto-compile ${f}"; }
    { name = "Tcl";     bin = "tclsh";  pkg = pkgs.tcl;            file = ./hello/hello.tcl;   run = f: "tclsh ${f}"; }
    { name = "AWK";     bin = "gawk";   pkg = pkgs.gawk;           file = ./hello/hello.awk;   run = f: "gawk -f ${f}"; }
    { name = "jq";      bin = "jq";     pkg = pkgs.jq;             file = ./hello/hello.jq;    run = f: "jq -rn -f ${f}"; }
    { name = "Babashka"; bin = "bb";    pkg = pkgs.babashka;       file = ./hello/hello.bb;    run = f: "bb ${f}"; }
    { name = "Lisp";    bin = "sbcl";   pkg = pkgs.sbcl;           file = ./hello/hello.lisp;  run = f: "sbcl --script ${f}"; }
    { name = "Prolog";  bin = "swipl";  pkg = pkgs.swi-prolog;     file = ./hello/hello.pro;   run = f: "swipl ${f}"; }
    { name = "OCaml";   bin = "ocaml";  pkg = pkgs.ocaml;          file = ./hello/hello.ml;    run = f: "ocaml ${f}"; }
    { name = "Haskell"; bin = "runghc"; pkg = pkgs.ghc;            file = ./hello/hello.hs;    run = f: "runghc ${f}"; }
    { name = "Rust";    bin = "rustc";  pkg = pkgs.rustc;          file = ./hello/hello.rs;    run = f: "rustc ${f} -o $tmp/r >/dev/null 2>&1 && $tmp/r"; }
    { name = "COBOL";   bin = "cobc";   pkg = pkgs.gnucobol;       file = ./hello/hello.cob;   run = f:  "cp ${f} $tmp/h.cob && cobc -x -free $tmp/h.cob -o $tmp/cb >/dev/null 2>&1 && $tmp/cb"; }
    { name = "Pascal";  bin = "fpc";    pkg = pkgs.fpc;            file = ./hello/hello.pas;   run = f: "fpc -v0 ${f} -o$tmp/p >/dev/null 2>&1 && $tmp/p"; }
    { name = "ASM";     bin = "clang";  pkg = pkgs.clang;          file = ./hello/hello.s;     run = f: "clang ${f} -o $tmp/a >/dev/null 2>&1 && $tmp/a"; }
  ];
  extras = [
    { name = "Brainfuck"; bin = "perl"; pkg = pkgs.perl;    file = ./hello/hello.bf;  run = f: "perl ${./hello/bf.pl} ${f}"; }
    { name = "make";      bin = "make"; pkg = pkgs.gnumake; file = ./hello/hello.mk;  run = f: "make -s -f ${f}"; }
    { name = "sed";       bin = "sed";  pkg = pkgs.gnused;  file = ./hello/hello.sed; run = f: "echo | sed -f ${f}"; }
    { name = "bc";        bin = "bc";   pkg = pkgs.bc;      file = ./hello/hello.bc;  run = f: "bc -q ${f}"; }
    { name = "Befunge";    bin = "perl"; pkg = pkgs.perl; file = ./hello/hello.bef; expect = "Hello, World!"; run = f: "perl ${./hello/bef.pl} ${f}"; }
    { name = "Whitespace"; bin = "perl"; pkg = pkgs.perl; file = ./hello/hello.ws;  run = f: "perl ${./hello/ws.pl} ${f}"; }
    { name = "Ook!";       bin = "perl"; pkg = pkgs.perl; file = ./hello/hello.ook; run = f: "perl ${./hello/ook.pl} ${f} | perl ${./hello/bf.pl}"; }
    { name = "LOLCODE"; bin = "lolcode-lci"; pkg = pkgs.lolcode; file = ./hello/hello.lol; run = f: "lolcode-lci ${f}"; }
    { name = "BQN"; bin = "bqn"; pkg = pkgs.bqn; file = ./hello/hello.bqn; run = f: "bqn ${f}"; }
    { name = "ArnoldC"; bin = "java"; pkg = pkgs.jdk21_headless; file = ./hello/hello.arnoldc;
      run = f: "cd $tmp && cp ${f} hello.arnoldc && java -jar ${arnoldcJar} hello.arnoldc >/dev/null 2>&1 && java hello"; }
  ];
  mkHello = name: list: pkgs.writeShellApplication {
    inherit name;
    excludeShellChecks = [ "SC2016" ];
    runtimeInputs = (map (l: l.pkg) list) ++ [ pkgs.coreutils ];    text = ''
      tmp=$(mktemp -d)
      export tmp
      ok=0
      total=0
      check() {
        name=$1; bin=$2; srcfile=$3; cmd=$4; expect=$5
        total=$((total+1))
        printf '\n\033[1;36m━━ %s ━━\033[0m\n' "$name"
        cat "$srcfile"
        printf '\033[2m--- 実行 ---\033[0m\n'
        path=$(readlink -f "$(command -v "$bin")" || true)
        t0=$(date +%s%N)
        out=$(sh -c "$cmd" 2>&1 || true)
        t1=$(date +%s%N)
        ms=$(( (t1 - t0) / 1000000 ))
        printf '%s\n' "$out"
        if [ "$out" = "$expect" ] && [[ "$path" == /nix/store/* ]]; then
          ok=$((ok+1))
          printf '\033[1;32m✔\033[0m %s ms  %s\n' "$ms" "$path"
        else
          printf '\033[1;31m✘\033[0m %s ms  %s\n' "$ms" "$path"
        fi
        printf '%s\t%s\n' "$name" "$ms" >> "$tmp/times"
      }
      ${lib.concatMapStrings (l: "check ${lib.escapeShellArg l.name} ${l.bin} ${l.file} ${lib.escapeShellArg (l.run l.file)} ${lib.escapeShellArg (l.expect or "hello, world")}\n") list}
      echo
      echo "$ok/$total"
      echo "--- 遅い順 ---"
      sort -t "$(printf '\t')" -k2 -nr "$tmp/times" | head -5
    '';
  };
  helloAll   = mkHello "hello-all"   langs;
  helloExtra = mkHello "hello-extra" extras;
in
{
  home.username = "admin";
  home.homeDirectory = "/Users/admin";
  home.stateVersion = "25.05";

  home.packages = (map (l: l.pkg) (langs ++ extras)) ++ [ helloAll helloExtra ];

  programs.zsh = {
    enable = true;
    shellAliases.nullpo = "cat ${./nullpo.aa}";
  };
}
