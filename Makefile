IVERILOG ?= iverilog
VVP ?= vvp
RTL := $(wildcard rtl/*.v)

.PHONY: test
test: build/arithmetic.vvp build/convnet.vvp
	$(VVP) build/arithmetic.vvp
	$(VVP) build/convnet.vvp
	$(VVP) build/convnet.vvp +biased
	$(VVP) build/convnet.vvp +weighted

build/arithmetic.vvp: $(RTL) tb/arithmetic_tb.sv
	mkdir -p build
	$(IVERILOG) -g2012 -s arithmetic_tb -o $@ $^

build/convnet.vvp: $(RTL) tb/convnet_tb.sv
	mkdir -p build
	$(IVERILOG) -g2012 -s convnet_tb -o $@ $^
