%def_enable details

Name: rdsu-locale
Version: 1.0
Release: alt1
Summary: Localized message and plural forms demo
License: MIT
Group: Text tools
Source: %name-%version.tar
BuildRequires: gcc make autoconf automake gettext-tools

%description
A GNU gettext demonstration with Russian messages, plural forms and an
optional detailed output mode.

%prep
%setup

%build
%autoreconf
%configure %{subst_enable details}
%make_build V=1

%check
msgfmt --check --statistics -o /dev/null po/ru.po

%install
%makeinstall_std

%files
%_bindir/%name
%_datadir/locale/*/LC_MESSAGES/%name.mo

%changelog
* Tue Dec 15 2026 Damir Minachev <mdd97@yandex.ru> 1.0-alt1
- Build localized demo and install the Russian catalog.
