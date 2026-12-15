all: locale/ru/LC_MESSAGES/rdsu-locale.mo

messages.pot: changed.c
	xgettext --from-code=UTF-8 --keyword=_ --add-comments=TRANSLATORS --omit-header -o $@ $<

catalog.po: messages.pot initial.po
	msgmerge --quiet initial.po messages.pot -o $@

locale/ru/LC_MESSAGES/rdsu-locale.mo: catalog.po
	mkdir -p $(dir $@)
	msgfmt --check $< -o $@
