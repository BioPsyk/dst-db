#!/usr/bin/env python3

import sys
import os
import logging
import argparse
import json
import csv
from collections import OrderedDict

#-------------------------------------------------------------------------------
# Constants

SCRIPT_NAME = "sks-to-csv"

#-------------------------------------------------------------------------------
# Logger setup

logger = logging.getLogger(SCRIPT_NAME)
logger.setLevel(logging.DEBUG)

basic_formatter = logging.Formatter(
  "[%(levelname)s] %(message)s"
)

stream_handler = logging.StreamHandler()
stream_handler.setLevel(logging.INFO)

stream_handler.setFormatter(basic_formatter)
logger.addHandler(stream_handler)

#-------------------------------------------------------------------------------
# Main tasks

column_ranges = {
  "category": (1, 3),
  "code": (4, 20),
  "started_at": (24, 8),
  "changed_at": (32, 8),
  "ended_at": (40, 8),
  "description": (48, 120),
  "a_group": (168, 3),
  "b_group": (171, 3),
  "c_group": (174, 3),
  "d_group": (177, 3),
  "e_group": (180, 3),
  "a_value": (183, 1),
  "b_value": (184, 2),
  "c_value": (186, 2),
  "d_value": (188, 1),
  "inclusion": (189, 25),
  "extra": (214, 1)
}

def parse_columns(line):
  result = OrderedDict({})

  for key, (start_pos, length) in column_ranges.items():
    start_pos -= 1 # The SKS specification uses 1-indexed arrays
    end_pos    = start_pos + length
    col        = line[start_pos:end_pos].strip()

    if col == "":
      col = None

    result[key] = col

  return result

def main(args):
  with open(args.input_path, "r") as f:
    writer = None

    for line in f:
      cols = parse_columns(line)

      if writer is None:
        writer = csv.DictWriter(sys.stdout, cols.keys())
        writer.writeheader()

      writer.writerow(cols)

#-------------------------------------------------------------------------------

if __name__ == "__main__":
  parser = argparse.ArgumentParser(prog=SCRIPT_NAME)

  parser.add_argument(
    "--log_level",
    type=str,
    choices=["error", "info", "debug"],
    help="Controls the log level, 'info' is default"
  )

  parser.add_argument(
    "input_path",
    type=str,
    help="Path to file to convert"
  )

  args = parser.parse_args()

  if args.log_level == "debug":
    stream_handler.setLevel(logging.DEBUG)
  elif args.log_level == "error":
    stream_handler.setLevel(logging.ERROR)

  main(args)
