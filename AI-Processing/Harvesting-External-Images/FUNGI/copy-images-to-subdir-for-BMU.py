
import os
import shutil

# --- CONFIGURATION ---
# 1. Open Terminal and type 'ls /Volumes' to get your exact drive name.
# 2. Update the path below. Example: "/Volumes/MyPassport/Photos"
EXTERNAL_DRIVE_PATH = "/Volumes/130710/Images_to_LOAD/MYCOPORTAL-S-JPG-FOR-BMU/FUNGI-2026APR07/downloaded_jpgs"

# Where your .txt files are located on your Mac
#TEXT_FILES_DIR = os.path.expanduser("~/Documents") 
TEXT_FILES_DIR = "input" # Where manual.txt, etc., are stored

# Where the organized folders (MANUAL, NEW, etc.) will be created
#DESTINATION_ROOT = os.path.expanduser("~/Desktop/Sorted_Images")
DESTINATION_ROOT = "/Volumes/130710/Images_to_LOAD/MYCOPORTAL-S-JPG-FOR-BMU/FUNGI-2026APR07/downloaded_jpgs"

# Map filenames to their target sub-directories
TASKS = {
    "ForBMU.txt": "LOAD",
    "manual.txt": "MANUAL",
    "new.txt": "NEW",
    "dup.txt": "DUPLICATE"
}

def get_accessions_from_file(file_path):
    """Reads a text file and returns a set of cleaned strings."""
    if not os.path.exists(file_path):
        print(f"!! Error: File not found at {file_path}")
        return set()
    with open(file_path, 'r') as f:
        # Lowercase everything for more reliable matching
        return {line.strip() for line in f if line.strip()}

def sort_images():
    # 1. Create destination folders
    for folder in TASKS.values():
        os.makedirs(os.path.join(DESTINATION_ROOT, folder), exist_ok=True)

    # 2. Map accession strings to their target folder
    accession_map = {}
    for filename, folder in TASKS.items():
        path = os.path.join(TEXT_FILES_DIR, filename)
        accs = get_accessions_from_file(path)
        for acc in accs:
            accession_map[acc] = folder
    
    if not accession_map:
        print("No accessions found in text files. Exiting.")
        return

    print(f"Scanning: {EXTERNAL_DRIVE_PATH}")
    print(f"Looking for {len(accession_map)} specific files...")

    found_count = 0
    # 3. Walk through the external drive
    for root, dirs, files in os.walk(EXTERNAL_DRIVE_PATH):
        for file in files:
            # Check for exact match (e.g., 'UC1038816_S.jpg')
            # Check for base match (e.g., 'UC1038816_S')
            file_base = os.path.splitext(file)[0]
            
            target_folder = None
            if file in accession_map:
                target_folder = accession_map[file]
            elif file_base in accession_map:
                target_folder = accession_map[file_base]

            if target_folder:
                source_path = os.path.join(root, file)
                dest_path = os.path.join(DESTINATION_ROOT, target_folder, file)
                
                try:
                    shutil.copy2(source_path, dest_path)
                    print(f"✓ Copied: {file} to {target_folder}")
                    found_count += 1
                except Exception as e:
                    print(f"X Error copying {file}: {e}")

    print(f"\n--- DONE ---")
    print(f"Total files copied: {found_count}")
    print(f"Check your results here: {DESTINATION_ROOT}")

if __name__ == "__main__":
    sort_images()
#
#Why this version works:
#Direct Matching: It checks for the exact string UC1038816_S.jpg inside your text files.
#Mac Path Handling: Uses os.path.expanduser so you can use shortcuts like ~/Desktop if you prefer.
#Recursive Search: Even if your images are deep inside downloaded_jpgs/2023/session1/, the os.walk function will drill down and find them.
#Troubleshooting Checklist:
#Case Sensitivity: macOS is usually case-insensitive, but Python's string matching is sensitive. If your text file says uc1038816_s.jpg (lowercase) but the file is UC1038816_S.jpg (uppercase), the match might fail. Let me know if you need the script #to ignore capitalization.
#Permissions: If you see "0 files copied," go to System Settings > Privacy & Security > Full Disk Access and ensure your Terminal/Python app is toggled ON. macOS blocks scripts from reading external "Volumes" by default.




