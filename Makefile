IVERILOG ?= iverilog
VVP ?= vvp
.PHONY: all test sanity reference sim lint clean
all: test
test: sanity sim
sanity:
	python3 scripts/sanity_check.py
reference:
	python3 scripts/reference_model.py
sim:
	mkdir -p results
	$(IVERILOG) -g2012 -Wall -s tb_vector_dot_product -o results/dot.vvp rtl/vector_dot_product.sv tb/tb_vector_dot_product.sv
	$(VVP) results/dot.vvp
lint:
	$(IVERILOG) -g2012 -Wall -tnull rtl/vector_dot_product.sv
clean:
	rm -rf results
