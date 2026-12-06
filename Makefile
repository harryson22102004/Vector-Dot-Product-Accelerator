IVERILOG ?= iverilog
VVP ?= vvp
.PHONY: sim sanity reference clean
sanity:
	python3 scripts/sanity_check.py
reference:
	python3 scripts/reference_model.py
sim:
	mkdir -p results
	$(IVERILOG) -g2012 -o results/dot.vvp rtl/vector_dot_product.sv tb/tb_vector_dot_product.sv
	$(VVP) results/dot.vvp
clean:
	rm -rf results
