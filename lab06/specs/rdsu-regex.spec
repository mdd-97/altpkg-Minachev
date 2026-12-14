Name: rdsu-regex
Version: 1.0
Release: alt1
Summary: POSIX regular expression filter and substitution tools
License: MIT
Group: Text tools
Source: %name-%version.tar
BuildRequires: gcc make

%description
Two command line utilities for filtering text, displaying capture groups
and performing a single substitution using POSIX extended expressions.

%prep
%setup

%build
%make_build -C sources

%check
%make -C sources check

%install
%make -C sources install DESTDIR=%buildroot bindir=%_bindir

%files
%_bindir/rxgrep
%_bindir/rxsub

%changelog
* Mon Dec 14 2026 Damir Minachev <mdd97@yandex.ru> 1.0-alt1
- Package the regular expression tools and run their comparison tests.
