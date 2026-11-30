SPECTECDIR = ../../spectec

.PHONY: test

test:
	rm -rf $(SPECTECDIR)/_specification
	$(MAKE) -C $(SPECTECDIR) _specification
	cd $(SPECTECDIR) && dune runtest _specification/test
