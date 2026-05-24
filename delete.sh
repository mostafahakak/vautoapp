#!/bin/bash

# Find and delete all Dart files starting with ._
find . -type f -name "._*.dart" -exec rm -v {} \;

echo "All ._*.dart files have been deleted."
