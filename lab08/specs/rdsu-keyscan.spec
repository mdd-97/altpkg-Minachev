%def_enable keypad

Name: rdsu-keyscan
Version: 1.0
Release: alt1
Summary: Autotools keyboard scanner laboratory
License: MIT
Group: Development/Other
Source: %name-%version.tar
BuildRequires: gcc make autoconf automake libncurses-devel

%description
Keyboard scanner with configurable function key recognition and a window margin.

%prep
%setup

%build
%autoreconf
%configure %{subst_enable keypad} --with-margin=2
%make_build

%check
%make check

%install
%makeinstall_std

%files
%_bindir/keyscan

%changelog
* Fri Dec 11 2026 Damir Minachev <mdd97@yandex.ru> 1.0-alt1
- Initial Autotools laboratory package.
