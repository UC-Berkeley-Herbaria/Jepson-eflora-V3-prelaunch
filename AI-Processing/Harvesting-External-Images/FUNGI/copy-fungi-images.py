#cut -d ',' -f 2 multimedia.csv > urls.txt
#python
import os
import urllib.request
from urllib.parse import urlparse

# --- CONFIGURATION ---
# Path to your text file containing one URL per line
URLS_FILE = "urls-x.txt"  
# Path to the directory where you want to save the JPGs
OUTPUT_DIR = "downloaded_jpgs"  
# ---------------------

def download_images():
    # Create the output directory if it doesn't exist
    if not os.path.exists(OUTPUT_DIR):
        os.makedirs(OUTPUT_DIR)
        print(f"Created directory: {OUTPUT_DIR}")

    # Check if the URL file exists
    if not os.path.isfile(URLS_FILE):
        print(f"Error: The file '{URLS_FILE}' was not found. Please update the script configuration.")
        return

    # Open and read the URLs file
    with open(URLS_FILE, 'r') as file:
        urls = [line.strip() for line in file if line.strip()]

    print(f"Found {len(urls)} URLs to process.\n")

    for index, url in enumerate(urls, start=1):
        try:
            # Parse the URL to extract the original filename
            parsed_url = urlparse(url)
            filename = os.path.basename(parsed_url.path)
            
            # Fallback if the URL doesn't have a clean filename
            if not filename or not filename.lower().endswith(('.jpg', '.jpeg')):
                filename = f"image_{index}.jpg"

            # Create the full local save path
            save_path = os.path.join(OUTPUT_DIR, filename)

            print(f"[{index}/{len(urls)}] Downloading {filename}...")
            
            # Set a standard User-Agent header to avoid 403 Forbidden errors from some servers
            req = urllib.request.Request(
                url, 
                headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'}
            )
            
            # Download and save the file
            with urllib.request.urlopen(req, timeout=15) as response:
                with open(save_path, 'wb') as out_file:
                    out_file.write(response.read())

        except Exception as e:
            print(f"❌ Failed to download {url}. Error: {e}")

    print("\n All downloads completed!")

if __name__ == "__main__":
    download_images()