Name: rdsu-trace
Version: 1.0
Release: alt1
Summary: File operations and syscall fault injection laboratory
License: MIT
Group: Development/Other
Source: %name-%version.tar
BuildRequires: gcc make python3 strace

%description
A small file operations program with signal handlers and a fault injection
suite executed during RPM build.

%prep
%setup

%build
%make_build -C sources all

%check
%make -C sources test

%install
install -D -m 755 sources/sequence %buildroot%_bindir/rdsu-sequence

%files
%_bindir/rdsu-sequence

%changelog
* Fri Dec 11 2026 Damir Minachev <mdd97@yandex.ru> 1.0-alt1
- Initial laboratory package with strace checks.
