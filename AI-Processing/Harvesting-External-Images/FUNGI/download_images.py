import os
import re
import time
import requests

# --- CONFIGURATION ---
INPUT_FILE = "FUNGI-CATALOG-UPDATES-2026NOV-URL-1.csv"
IMAGE_DIR = "herbarium_images"

# Create target directory for images if it doesn't exist
os.makedirs(IMAGE_DIR, exist_ok=True)


def extract_urls_from_file(filepath):
  urls = set()
  if not os.path.exists(filepath):
    print(f"Error: Could not find '{filepath}' in this directory.")
    return []

  with open(filepath, "r", encoding="utf-8") as f:
    for line in f:
      # Find all URLs matching http/https ending in .jpg
      found = re.findall(r"https?://[^\s:]+\.jpg", line)
      for url in found:
        urls.add(url.strip())
  return list(urls)


def main():
  urls = extract_urls_from_file(INPUT_FILE)
  if not urls:
    print("No URLs found. Make sure your CSV file is in the same folder.")
    return

  print(f"Found {len(urls)} unique image URLs. Starting download...")

  for i, url in enumerate(urls):
    filename = url.split("/")[-1]
    filepath = os.path.join(IMAGE_DIR, filename)

    if os.path.exists(filepath):
      print(f"[{i+1}/{len(urls)}] Skipping (already exists): {filename}")
      continue

    print(f"[{i+1}/{len(urls)}] Downloading {filename}...", end=" ")
    try:
      response = requests.get(url, timeout=20)
      if response.status_code == 200:
        with open(filepath, "wb") as f:
          f.write(response.content)
        print("SUCCESS")
      else:
        print(f"FAILED (HTTP Status: {response.status_code})")
    except Exception as e:
      print(f"ERROR: {e}")

    # Brief pause so we don't overwhelm the server
    time.sleep(0.5)

  print(
      f"\nFinished! All downloaded images are saved in the '{IMAGE_DIR}' folder."
  )


if __name__ == "__main__":
  main()