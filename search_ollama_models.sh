#!/usr/bin/env bash
set -euo pipefail

BASE_URL="https://ollama.com/library"

usage() {
  echo "Usage: $0 [keyword]"
  echo
  echo "Without keyword: lists all model names from $BASE_URL"
  echo "With keyword:    lists model:variant tags matching the keyword"
  echo
  echo "Examples:"
  echo "  $0                # list all models"
  echo "  $0 codellama      # list all codellama tags"
  echo "  $0 codellama:7    # list only codellama tags containing ':7'"
  exit 1
}

if [[ $# -gt 0 && ( "$1" == "-h" || "$1" == "--help" ) ]]; then
  usage
fi

keyword="${1:-}"

# 1. Get list of models (without versions)
models=$(curl -s "$BASE_URL" \
  | sed -n 's/.*href="\/library\/\([^":]*\)".*/\1/p' \
  | sort -u)

if [ -z "$keyword" ]; then
  # No argument → just list model names
  echo "$models"
else
  # Extract the base model name from keyword (before colon if present)
  base_model=$(echo "$keyword" | cut -d: -f1)

  # Check if that model exists in root list
  if ! echo "$models" | grep -qx "$base_model"; then
    echo "No model found for keyword '$keyword'" >&2
    exit 1
  fi

  # Fetch only that model’s page and extract its variants
  curl -s "$BASE_URL/$base_model" \
    | sed -n 's/.*href="\/library\/\([^"]*:[^"]*\)".*/\1/p' \
    | sort -u \
    | grep -i "$keyword"
fi
