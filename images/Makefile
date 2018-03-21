GRAPHS := $(shell find . -name "*.gv")
GRAPHS_PNG := $(patsubst %.gv,%.png, $(GRAPHS))

all: graphs-generation

graphs-generation: $(GRAPHS_PNG)

$(GRAPHS_PNG): %.png: %.gv
	dot -Tpng $< -o $@

clean:
	rm $(GRAPHS_PNG)
