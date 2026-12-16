#!/usr/bin/python26
# -*- coding: utf-8 -*-

# Written by frank.jiao
# Usage wExcel -t<template> [-s<SheetNo>] -x<x> -y<y> -o<output.xls> [FILE]

import xlwt, xlrd
from xlutils.copy import copy
import sys, re, getopt

#全体関数
def show_help_and_exit():
	print >>sys.stderr, 'Usage:  wExcel [-t<template> -s<SheetNo> -x<x> -y<y>] -o<output.xls> [FILE]'
	sys.exit(1)

def save_with_no_template(ano, ax, ay, aoname, ai):
	wb = xlwt.Workbook(encoding='utf-8')
        csh = wb.add_sheet(str(ano));

	tx = ax
	ty = ay
	for line in ai:
        	line = line.strip()
        	words = line.split(' ')
        	for v in words:
                	csh.write(tx, ty, v)
                	ty = ty + 1
        	ty = ay
        	tx = tx + 1

	wb.save(aoname)

def _getOutCell(outSheet, rowIndex, colIndex):
	row = outSheet._Worksheet__rows.get(rowIndex)
	if not row: return None
	cell = row._Row__cells.get(colIndex)
	return cell	
	
def save_with_template(ano, ax, ay, aoname, ai, atmpl):
	rb = xlrd.open_workbook(atmpl, formatting_info=True)
	wb = copy(rb)
	csh = wb.get_sheet(ano)
	
	tx = ax
        ty = ay
        for line in ai:
                line = line.strip()
                words = line.split(' ')
                for v in words:
			previousCell = _getOutCell(csh, tx, ty)
                        csh.write(tx, ty, v.decode('utf-8'))
			if previousCell:
				newCell = _getOutCell(csh, tx, ty)
				if newCell:
					newCell.xf_idx = previousCell.xf_idx

                        ty = ty + 1
                ty = ay
                tx = tx + 1

        wb.save(aoname)


#全体変数
__templ = ""
__sheetno = 1
__xstart  = 1
__ystart  = 1
__output  = ""
__file    = None
__wb      = None
__cursheet= None


#オプションチェック
try:
	opts, args = getopt.getopt(sys.argv[1:], 't:s:x:y:o:')
	if len(opts) == 0 :
		show_help_and_exit()
	#オプションチェック
	for x, y in opts:
		if x == '-t':
			__templ = y
		elif x == '-s':
			__sheetno = int(y)
		elif x == '-x':
			__xstart  = int(y)
		elif x == '-y':
			__ystart  = int(y)
		elif x == '-o':
			__output  = y
except getopt.GetoptError:
	show_help_and_exit()

#必須OPT
if __output == "":
	print >>sys.stderr, '-o<output.xls> is requrement'
	show_help_and_exit()

__xstart = __xstart - 1
if __xstart < 0 or __xstart > 65535:
	print >>sys.stderr, '-x<x> 1-65536'
	show_help_and_exit()

__ystart = __ystart - 1
if __ystart < 0 or __ystart > 255:
        print >>sys.stderr, '-y<y> 1-256'
        show_help_and_exit()

__sheetno = __sheetno -1
if __sheetno < 0:
	print >>sys.stderr, '-s<sheetno> 1-'
	show_help_and_exit()


#引数チェック
try:
	if args:
		__file = open(args[0]);
	else:
		__file = sys.stdin
except IOError, (errno, strerror):
	print >>sys.stderr, "I/O error(%s):%s,%s" % (errno, strerror, args[0])
	sys.exit(1)

#wb 
if __templ == "":
	save_with_no_template(__sheetno, __xstart, __ystart, __output, __file );
else:
	save_with_template(__sheetno, __xstart, __ystart, __output, __file, __templ);

sys.exit(0)



	
