# Makefile for micro C parser

CC = gcc
CFLAGS = -Wall -g

all: parser

parser: lex.yy.c y.tab.c
	$(CC) $(CFLAGS) -o parser lex.yy.c y.tab.c -lfl

lex.yy.c: 220101103.l y.tab.h
	flex 220101103.l

y.tab.c y.tab.h: 220101103.y
	yacc -d 220101103.y

clean:
	rm -f parser lex.yy.c y.tab.c y.tab.h *~

test: parser
	./parser < test.mc

.PHONY: all clean test