.PHONY: generate
generate:
	GC_DONT_GC=1 crystal-alpha run scripts/generator.cr -p -s --error-trace
	crystal-alpha tool format src/mcprotocol/*
