SRC   := $(wildcard src/*.v src/*.sv)
TB    := $(wildcard tb/*.sv)
TESTS := $(patsubst tb/%.sv,build/%,$(TB))

tests: $(TESTS)

build/%: tb/%.sv $(SRC)
	mkdir -p build/
	verilator --trace -Wno-fatal --binary --top-module $* -Mdir build/$*_obj -o $* $(SRC) $<
	cp build/$*_obj/$* $@

run: build/$(TB_NAME)
ifndef TB_NAME
	$(error usage: make run TB_NAME=tb_alu)
endif
	./build/$(TB_NAME)

clean:
	rm -rf build

.PHONY: tests run clean


