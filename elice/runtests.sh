#!/bin/bash

set -e
trap report 0

function report() {
  if [ "$?" != "0" ]; then
    if [ -s "$ERRORS" ]; then
      cat "$ERRORS"
    fi
    echo "Tests failed"
  fi
}

function testrun() {
  ERRORS=testout/$1.warn
  (cd testout && ../elice -g ../tests/$1.pb -o $1 -save-temps) 2>testout/$1.warn
  (cd testout && ./$1) >testout/$1.out 2>testout/$1.err
  cmp tests/$1.out testout/$1.out
  if [ -e tests/$1.warn ]; then
    cmp tests/$1.warn testout/$1.warn
  elif [ -s testout/$1.warn ]; then
    echo "compiling tests/$1.pb produced warnings:"
    cat testout/$1.warn
  fi
  if [ -e tests/$1.err ]; then
    cmp tests/$1.err testout/$1.err
  elif [ -s testout/$1.err ]; then
    echo "testout/$1 produced error messages:"
    cat testout/$1.err
    false
  fi
}

function prepare() {
  rm -rf testout
  mkdir testout
}

prepare

testrun basics
testrun decl
testrun array
testrun arith
testrun loops
testrun procedures
testrun peekc
testrun lists
testrun listparms
testrun swapelements
testrun strings
testrun files
testrun pointers
testrun sort
testrun data
testrun compiler
testrun unions

#rm -rf testout
