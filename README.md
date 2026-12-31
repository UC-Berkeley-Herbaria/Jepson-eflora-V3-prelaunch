
# From Cradle to Grave:  Everything you never thought you needed to know about preparing and loading major revisions to the Jepson eFlora 

## Updated now to include changes for the new herbariadb website


When the ICPN and Jepson eFlora were first developed as BerkeleyDB hash tables and published online with perl scripts, they were interconnected by design.  The various perl scripts accessed each hash table to find the information needed for the page being accessed.  After 2014, when the eflora was converted to a php website with a SQLite3 database, that linkage was broken.  After that time, loading new revisions online only required `errata.txt`, `smasch_taxon_ids.txt`, and `eflora_treatments.txt` to be processed.   Over the years, the updating process became more complex as problems were reported by users.  Fixing those issues  involved creating an ever increasing number text file assets than overwrote or ammended the content of the primary eflora treatments text file, `eflora_treatments.txt`.  All of these assets will need to be loaded to mariaBD and used in some fashion by the new UI.  When `eflora_treatments.txt` is retired, these text file assets will also be retired.  However their content will need to be accessed by the main eflora table and the eflora editors will need to be able to add new entires as well as edit old ones.

### Step 1. **Updating `smasch_taxon_ids.txt`**

Prior to 2023, new names that needed to be added to `smasch_taxon_ids.txt` were extracted directly from `eflora_treatments.txt` and `icpn_current.txt` by their respective `sanity.pl` perl scripts.  The names without codes would output to screen and the technical editor (TE; currently Jason Alexander) would then need to edit `smasch_taxon_ids.txt` to add the new names.  This means that at the very last step before performing all of the make table scripts, the TE had to add all the ID's so that the main eflora table had an ID for every new taxon page.  

In the versions of the eflora loading scripts before 2018, it was actually possible to add names to the eflora that were not in `smasch_taxon_ids.txt`.  The sanity script would report to the user that the name was not found, but the TE could process through all the make table scripts and load the eflora anyway.  Names that were not found in `smasch_taxon_ids.txt` but were found in the `eflora_treatments.txt` were given temporary taxonID's.  Those temporary IDs were replaced as the new names were added to `smasch_taxon_ids.txt`.

Between 2006 and 2018, duplicate names in the `smasch_taxon_ids.txt` were never addressed.  So the eflora was loaded with the last taxonID found with a name in that file.  The eflora taxon page links were not very consistent each time the database was reloaded due to these issues.

A regular culling of accidental duplicate numbers and duplicate names was instituted in 2020 in order to stabilize all eflora species page links.  At this time, a dummy taxon ID was no longer assigned to names in `eflora_treatments.txt` that was not in `smasch_taxon_ids.txt`.  The record would simply not load in the eflora.DB SQLite3 table because the record had to have a number.  Records with NULL as the taxonID were identified as errors and skipped.

After October 2026, all new taxon ids have to be entered into the `eflora_name_ids` table in MariaDB when a new name is added to `icpn_current.txt` for the new revision. The new table does not allow duplicate numbers or names.  `smasch_taxon_ids.txt` is now considered retired. 


### Step 2. **`icpn_current.txt` history and major modifications**

The ICPN  was designed in to be the primary synonymy and accepted name reference table for the entire Jepson eFlora.  The interconnectivity between the hash tables was insurance that the eflora pages and the ICPN pages would never break. After 2014, when the eflora was converted to a php website with a SQLite3 database, that linkage was broken. The SQLite3 database could not easily reference the ICPN hash table.  The ICPN perl scripts did not even know the SQLite3 version of the eFlora existed.   The ICPN was left for over a decade in a state of decay.  As a result, the eFlora became the primary reference database, even though by design it did not include all known synonyms of any one particular taxon.  Between 2013 and 2026, the ICPN continued to reference the 2013 version of the eflora hash table that, over time, diverged from what was actually online in the Jepson eFlora.  With each revision, more links were being broken in the ICPN.  By 2023, that divergence was very noticeable and people started to regularly complain about broken links to the eFlora in the ICPN.

Prior to 2023, the only person who was allowed to edit the contents of the main icpn text file `icpn_current.txt` was Tom Rosatti, the ICPN editor (IE).  The Jepson eflora editors and staff (JE) provided the IE with all the new names being added to the next revision.  These names needed to have at least a basic icpn entry before the eflora revision is uploaded to the website.  If there is no icpn entry, search results and the icpn links in `eflora_display.php` will be broken.  

In 2018, several years after his official retirement, Tom stopped adding his backlogged set of synonyms published in the 2012 book that were not added to `icpn_current.txt` before publication. He created a new tag line labeled `Current JFP synonyms` to hold these backlogged synonyms.  This decision was made due to his transition to a volunteer-status and he was no longer working full time.  Unfortunately, the lack of a full-time editor created many downstream issues.

One issue is the delay in getting the new names into the icpn before the revision deadline.  Without a full-time editor, there was not enough time to get all names from a revision completely entered before it went live. As a result, the TE would need to make dummy records for all of the new names in `eflora_treatments.txt` that are not in `icpn_current.txt`.  From 2016 until 2023, over 1000 dummy records and synonymy error fixes were added to the icpn loading script by the TE to temporarily fix these issues for online display.  A few here and there were given to Tom on a case by case basis when he had time to fix general errors.  Since Tom was retired and only worked part time, a very small percentage of these problems were fixed before he left the project in early 2024.

Another issue that was often noticed among eFlora users was the differences between the specimen distribution maps on the original CCH portal versus what specimens were shown on eflora maps.  As a result of these names being only in a new line field that was not parsed, many specimens from the CCH that were determined as these synonym names were not added to eflora maps.  After a major revision, if a frequently used old name was not added directly to `icpn_current.txt` or `eflora_treatments.txt` (authors are not required to list all synonyms for any particular taxon and have been known to drop a few from revision to revision), then the maps would drastically change after a revision is published. Many fewer specimens would be used to create maps in the eFlora due to its more limited synonymy list.  

The maps in CCH would have these specimens because all the names from the original 1993 manual and all the names from the 2012 manual were added to the cch_synonymy table by Dick Moe.  Dick Moe also found many more synonyms via online synonymy portals like **Tropicos** than those listed in the icpn or the eflora.  Dick Moe created a cch synonymy hash table that listed a name plus all of the synonyms attributed to that name.  The CCH `nomsyn` and `taxsyn` were hash table that corrected synonymy for the 2003-2018 CCH website.  It was developed in parallel with icpn but contained 15,000+ more synonyms than the eflora or icpn combined.  So for many years, CCH had much more comprehensive specimen maps than the eFlora.  After each successive revision, the map differences become more stark and concerning for eflora users.

The only fix these mapping issues was to completely modernize the ICPN and bring it top to the technical level of 
the eflora.  A shared CCH-eFlora-ICPN synonymy table was the only solution to these issues.

When CCH1 was retired in 2024, the TE created a `cch_synonymy` table  that was the reservoir that held all of the combined ICPN, eflora and pre-2018 CCH synonymy hash tables.  First, `nomsyn` and `taxsyn` were split the into sections in order to add all those synonyms to `cch_synonymy`. All of the names in the icpn were added followed by all the names in the eFlora.  The `cch_synonymy` was meant to be an intermediate stage resource.  Eventually all of these names needed to be added to `icpn_current.txt`.  The goal was to make the ICPN the taxonomic backbone of the entire eFlora and CCH.  

In 2025, the names from the cch_synonymy table were processed into a basic format needed by `icpn_current.txt`.  These basic records need all of the minimum-level status categories added for it to be functional in the ICPN.  Between 2025 and 2026, over 8000 cch synonyms were added `icpn_current.txt`. Eventually the ICPN will entirely replace `cch_synonymy` as the taxonomic backbone of the eFlora maps.  At which time, the CCH1 database will rely on the 'icpn' table and `cch_synonymy` will be retired.

The next issue became ever more apparent overtime until complaints by users were so common that they could no longer be ignored.  The lack of a full time editor meant that only names and synonyms treated in the new revisions added to `eflora_treatments.txt` were fully treated and edited in the ICPN.  In addition to the `Current JFP synonyms` listing the backlogged synonyms that were not entered into the ICPN before the publishing of the book in 2012, there were many hundreds of synonyms added during the early phases of the Jepson Flora project that were not added to the book treatments.  These synonyms were fully investigated by eflora authors and fully annotated by Tom.  However, the accepted name was the one recognized at the time it was added to the ICPN.  The lack of a full time editor meant that there was not enough time to revise these pre-2012 synonyms when an accepted name was changed in `eflora_treatments.txt`.  The presence of accepted names in the ICPN that did not match the accepted name in the current eflora caused conflicts in the synonymy between the two site.  Because the ICPN hash table was not integrated with the new eflora synonymy table in the 2014-onward SQLite3 database, the ICPN slowly degraded in accuracy.  The old hash file that the ICPN accessed to display a link to eflora accepted names would generate broken links on the icpn taxon page.  Since the accepted name in the old eflora hash table was no longer an accepted name in the SQlite3 database, this linkages between the eflora and icpn displayed a broken link.  As more revisions were added to `eflora_treatments.txt` the conflicting synonymy and broken links became more apparent to users.  Eventually, the TE had to remove all of the linkages from the ICPN to the eflora by deleting the link to the 2013-era eflora hash table.

Before the 2012 edition of the Jepson Manual (TJM2) was published, the ICPN was edited by a suite of staff working on treatments.  All of the fields were regularly updated and very few names were left in an unfinished state.  Not all names changed between the last update of the 1993 edition of the Jepson Manual.  Many names only had a few field tags.  The ICPN was designed to be the TROPICOS-like backbone to the eFlora.  Therefore the ICPN was supposed to be the one-stop reference for all names applied to California plants.  After 2012, Tom was the only person left who edited the ICPN.  At the time, this may have seemed to be enough to keep the ICPN updated.  Over the next decade, many fields in the synonyms not treated in the eFlora became out of date compared to other sources online and the eFlora itself.  Other fields have lost a sense of purpose with all of the online synonymy resources currently available.  Clearly in the beginning of the ICPN, there were few online resources available.  The staff working on the Jepson Manual relied upon the ICPN to record information that was hard to find in print.  Over time, the ICPN was relied upon less and less as a resource to record this level of information and the fields became orphaned, with no newly added taxa having information added to these fields.  In the current online version of the ICPN on herbariaDB, the following fields have been dropped as being no longer relevant.  The data is archived on BOX if anyone seeks to know what was in a species entry at any one time in the past.  There is just no longer enough staff to keep these fields updated and in sync with information available in Tropicos and other online taxonomic databases.  The following list of fields are ones that are no longer displayed in the herbariadb version of the ICPN.  

**1. Geography**
THis field appears to have been a pre-eflora method to display information that is now in the eFlora Ecology and Geographic distribution fields.  The data in the eFlora is now the primary source for this information and this field not included in the ICPN database on herbariaDB

**2. LINK**
This field is a http  internet link to some relevant information on the web for the taxon within which it is included.  The LINK is not unique.  A taxon can have more than one LINK entry. Many of the website have gone dark that are included in this field.  It has never been updated to make sure all urls are current.  Also, the old http urls are insecure and present a security issue when displayed online.  LINK has been retired and not included in the ICPN database on herbariadb.

**3. Variant Spelling**
Variant Spelling is in conflict with the JFP Status rank **14, orthographic variant of name treated elsewhere is this index**  The TE found that there was no reason why some entries had full orthographic variant entry in the ICPN and others were included in this field.  All of the names in Variant Spelling have been given a JFP 14 status rank in the ICPN database on herbariadb.

**4. Effort**
Effort is an internal only note Tom and other would give to a taxon entry indicating wether or not there needed to be more investigation into an issue with the name.  The significance of this field has been lost over time.  All issues indicated by Effort lines have been resolved in the eflora. Effort has been retired and not included in the ICPN database on herbariadb.

**5.  AN and Author Note(s)**
The Author Notes field has been inconsistently applied over time to new entries in the ICPN, with and without capital N in Notes, with singular and plural Notes and an abbreviated AN instead of spelling it out fully.  In all cases these variants were used as a note that the author names in the above taxon line followed the abbreviations in Authors of Plant Names.  The process for checking this has passed fully from the ICPN to the eFlora.  The Jepson editors and staff check for author spellings before a major revision and do not check it again anymore for the ICPN.  This field has been retired. It not included in the ICPN database on herbariadb.

**6. Synchronization with TJM2**
This field was used as a housekeeping note to make sure TJM2 authors checked the ICPN versus the most recent treatment submitted for publication. This field has been retired. It is not included in the ICPN database on herbariadb.

**7. Pending**
This field was used by Tom as a note that he was still working on finding more information regarding a future name change.  That process has been entirely superseded by the Jepson Editors when evaluating treatments for the next revision. In addition, there are multiple JFP ranks for names that have a persistent pending status: 1c, PENDING; 1c, PENDING;1c, PENDING;1c, PENDING; and so forth.  All future pending and tentative names should be given a full entry and given one of the status ranks.  A future eflora revision will determine when the taxa with these PENDING ranks will have a formal status rank.

**8. Previous JFP synonyms**
This field generally contains a confusing mix of synonyms that should otherwise be in TJM synonyms or TJM2 synonyms.  Some taxa have the previous name that was a synonymy before a genus changed the accepted name to a name previously in synonymy.  Others have a list that seem to be a mix of all the synonyms from TJM, TJM2 and ones not yet added to the ICPN.  There are only 17 uses of this field tag.  All synonyms in this field are being added to the ICPN.  This field has been retired. It not included in the ICPN database on herbariadb.

**9. Synonyms not explicitly cited in TJM**
This field is like Previous JFP synonyms.  These names should have a full ICPN entry and not be added as a field tag in the accepted name entry.   There are only 2 uses of this field tag.  All synonyms in this field are being added to the ICPN.  This field has been retired. It is not included in the ICPN database on herbariadb. 

**10.  Source ([a-z])**
There is a confusing and sometimes non-linear series of Source A, Source B, Source C, etc field tags in the ICPN.  Most are followed by one or more Comments field tags.  An entry should only have a single Source line and a single Comments line.  To resolve this issue, the first chronological source is selected and made the Source field tag.  All others are combined into a long comments section, with each section attributed to the source corresponding to it. .  Once all entries have been converted, anything above the first source and first comment are now retired in the ICPN and no longer used. Only the First Source and the combined comments are included in the ICPN database on herbariadb. 

**11.  Notes on Publication of Name**
For most uses of this field tag, this is a citation of the original type publication of the name being treated.  FOr most new names in all revisions to the eFLora this field has not been used.  In the past it was undoubtedly useful to have a note on the publication name when that information was hard to find.  Most of these citations can now be found on Tropicos.  In addition, no one is assigned to keep these citations up to date.  The type publication can change over time due to evolution of taxonomic knowledge.  This field has become unreliable and is now retired.  It is not included in the ICPN database on herbariadb. 

**12. KM citation**
The field tag KM citation was only added when the Source was Kartesz & Meacham.  Other sources has the citation added in the same line as the source or in the folllowng Comments field tag. Originally the KM citation and source followed this format:
Source: Kartesz and Meacham
KM citation: Munz, P.A. in collaboration with D. D. Keck. 1968.

In order to clean up the Source field and make it consistent across all entries, the above KM citation is now displayed as follows:	
Source: Kartesz & Meacham: Munz, P.A. in collaboration with D. D. Keck. 1968.

**Special Problem 1: Handling of Homonym genera and species.**

Nicotiana nana Lindl. is a synonym for  Hesperochiron californicus (Benth.) S. Watson.  The current eFlora database hierarchical design, the previous arrangement of icpn_current.txt, and the taxon ID assignment cannot handle more than one genus name per family.  So a Nicotiana species in Hydrophyllaceae cannot be included in the online ICPN or the eflora as the species would automatically be assigned to the Solanaceae family. FOrtunately these are rare and are skipped from being loaded into the online database, even though they may have full synonym entries.
Species homonyms used to be skipped altogether before the homonym Leptosiphon aureus Benth. was removed as a synonym of Leptosiphon acicularis (Greene) Jeps.

**Special Problem 2: incomplete Current Status Authority and Current Status Date assignments.**

Before the publication of the 2012 Jepson Manual, the ICPN was based on the 1993 Jepson Manual.  Updates were made directly into the ICPN.  When some names were specifically edited with new editorial commentary, the Current Status Authority was changed to TJM2 if that name change was known to be printed in the upcoming 2012 edition.  If the names change was not included the person's name or a variation of JFP (Jepson Flora Project) was used.  To save time, if there were no changes to a name in the upcoming manual the name was left in the incomplete state of the first time it was imported into the ICPN, such as this example:
.Grindelia squarrosa (Pursh) Dunal var. serrulata (Rydb.) Steyerm.
Family: ASTERACEAE
Source: TJM
Current Status: 2, accepted name for taxon naturalized in CA
Current Status Authority: TJM

However this is technically incorrect.  The name was evaluated and accepted in the 2012 Jepson Manual.  Looking around in the ICPN at oter Grindelia entries, you find that most of the Grindelia changes for the upcoming 2012 publication werw made on Current Status Date: 3 Feb 2011.  So technically for this entry, it should read 

.Grindelia squarrosa (Pursh) Dunal var. serrulata (Rydb.) Steyerm.
Family: ASTERACEAE
Source: TJM
Current Status: 2, accepted name for taxon naturalized in CA
Current Status Authority: TJM2
Current Status Date: 3 Feb 2011

However this was not done throughout most of the names that remained accepted in the 2012 manual.  For the online ICPN database, this required a change.  There must be a Authority and a Date.  So the TE is actively adding the TJM2 status authority to those accepted names treated in the 2012 manual and adding the date in which other names in that genus were updated for the manual. 

A similar issue was created in the early Jepson eFlora revisions.  In the ICPN, you cannot tell what name changes were part of what revision.  From 2013 until around 2024, the Current Status Authority was added as either JFP, Tom Rosatti, or TJM2 and the data at which Tom edited the ICPN entry.  Recognizing that users need to be able to know what ICPN names were changes in specific eFlora revisions, all names now are added before the eFlora revision is published live on the web.  The current status authority and date follow this formatting:
Correspondence 1: Treatment and author notes submitted for Revision 13 of the Jepson eFlora
Current Status Authority: Revision 13 of the Jepson eFlora
Current Status Date: 13 January 2025

A basic correspondence entry is added following the format sometimes used in the ICPN for revisions prior to 2024.  Entries for all revisions from 2013 until 2023 are being retroactively modified to fit this format.

**Special Problem 3: Efficient handling of the ICPN field tags Correspondence 1 though 13 and Editorial Comments1 through Editorial Comments13**

Currently there are 13 Correspondence fields and there are 13 corresponding Editorial Comments fields in the icpn table.  This is not an efficient method of storing the comments.  If there are ever more than 13, a new set of fields needs to be created.  With the new UI, this is not practical.  In early 2027, a ICPN  Correspondence table will be created.  The taxonID will link the icpn taxon entry with the list of comments for that taxon.  In the online ICPN taxon treatment display, that table will be shown.  An additional Editorial Comments table will be created to handle that information and will be treated the same way online.  This will allow the Jepson eFlora editors and staff to edit the correspondence and comments entries within the UI and will allow an unlimited number of new correspondence and comments entries to be added in the future.

#### Conclusions
The only solution that could fix all of these issues was to completely modernize the ICPN and bring it to to the technical level of the eflora.  For the herbariadb website, an entirely revised version if the ICPN was created.  Now all data are displayed through the `icpn` table.  By the time the website went live in October of 2026, many of these issues were not completely resolved.  Over time, all the data updates will be completed.  A UI is currently being designed that will address the primary issue.  The ICPN can not function as the backbone of the Jepson eFlora with only a single person making changes.  The Jepson editors and staff need to be fully involved with the creation of the entries needed for all future revisions.  This process needs to be year-round and not all at once a month before the publishing of a new revision.

### Step 3. **`eflora_treatments.txt` history and major modifications **


### Step 4. **Updating icpn webpages and icpn eflora linkages**


### Step 5. **Updating the Illustration and Revised Illustration linkages**

At the time of Launch in 2012, the illustrations were only in the manual. Users wanted to see them in the eFlora as well. So during the creation of the eBook, several different people at UC Press were assigned to split the publication-quality plates used in the book into separate image elements, one image per illustration. Some illustrations contained more than one taxon element and the others had only one. Each element was extracted from the image with a taxon name and a unique code that identified in some fashion the plate or page number from which the image came and then a number from upper left to lower right for each element in the plate.  For example, you can derived several bits of metadata from this series that follows:

```
f0973-01.png	Cordylanthus pringlei
f0973-01.png	Cordylanthus ramosus
f0973-03.png	Cordylanthus tenuis subsp. barbatus
f0973-03.png	Cordylanthus tenuis subsp. brunneus
f0973-03.png	Cordylanthus tenuis subsp. capillaris
f0973-03.png	Cordylanthus tenuis subsp. pallescens
f0973-04.png	Dicranostegia orcuttiana
f0973-05.png	Kopsiopsis hookeri
f0973-05.png	Kopsiopsis strobilacea
```

The images were on page 973 of the TJM2 2012 manual.  The first upper left element has two taxa, Cordylanthus pringlei and Cordylanthus ramosus.  Image element 2 is missing, for no known reason.  Image element has 4 taxa.  Image element has 1 taxon and so forth.  All of these elements were saved into a text file called `name_illus_paris.txt`.  In the new SQLite3 version of the eflora created by David Baxter, these were loaded via a perl script that created a SQL loading script by the following process.  FIrst, a `taxonID` or TID was determined from the name.  That TID was used to link this illustrations table to the main eflora species page for that taxon.  The image name was added to the field for the taxon that corresponds to the entry in the text file.  So, both Cordylanthus pringlei and Cordylanthus ramosus had `f0973-01.png` added to the file name field.  In eflora_display.php, each species page looks or an entry in the illustrations table.  If there is an entry, then a link is created using that file name plus the directory where the illustrations are located on the server. If there is no illustration, then that section of the species page is blank.  
The `name_illus_pairs.txt` is a bit inconsistent.  First, the file names have several different variants for unknown reasons.  I expect that it is because different people were assigned sections and they used a slightly different naming convention.  The prefix variants have no discernible meaning.  The `f` plus page number variant is used in around 1680 image entry lines.  The `fp-` plus page number variant is used in around 2880 image entries lines.  The `fp` plus page number variant without dashes is used in around 24 image entry lines. The `p` plus page number variant is used in around 360 image entry lines.  There are also typos in the image file names that persisted for years.  The file names in the server for a unknown number of images do not have the exact names that is present in the text file.  There has no direct way to tell online if all the records in this file create a valid link online.  So for years some images were broken links.  These were only corrected when users found images with broken links and emailed staff.  In those cases the text file was modified to the file name present on the server.  
Second, there were a hundred or so images in the server that had no entry in the text file.  I discovered these and added them to the end of the text file around 2020.  Some Penstemon, most Atriplex, and a few others had consistently broken links from 2014 until I fixed them in 2020.  We are still finding errors to this day regarding misnumbered or misnamed images.

Third, there is a high resolution directory on the pre-2026 website server directory that contains these illustrations.  The original `eflora_display.php` page was designed to display the low resolution images on the eflora page.  If a user clicks on the image, then a high resolution version would appear fill screen.  Prior to 2020, this was active in the online Jepson eFlora.  There was an added link to the illustration image that pointed the user to the high resolution directory and allowed users to download the publication-quality image directly from our servers.  After 2020, this was retired and we no longer showed high resolution images online.  Clicking on the image shows just the low resolution illustration image.

Fourth, there are skipped numbers in the series in this file.  There are many skipped numbers but a total count is unknown.  It is also not known if there is actually an image file for each of these skipped numbers.  A comprehensive analysis between the image files in the server directory and the presence or absence of those numbers in this file has never been done.  For skipped numbers, it is possible the original person at UC Press accidentally skipped the number and there is actually no image for that number (see the example above where there is no f0973-02.png).  It is also possible that there is a image for that number, but the person at UC Press never split that image from the plate and we have an illustration from the book that was never in the eFlora (but it should be).  Lastly, it is possible that there is an image with that missing number on the server, but the person at UC Press skipped adding that number to the text file.  In the past I have found numbers in the text file that have no image in the server.  It was resolved by figuring out the text file image was minumbered.  I have found images in the server directory not in the text file (for example all of the skipped Triplex illustrations).  Also, I have found images that have a second illustration in the image but the second entry was never added to the text file (this happened in Penstemon).  Until some sort of comprehensive check of this file versus the book plates versus the images on the server are done, we do not know how many illustrations are still missing from the online Jepson eFlora.

Lastly, from 2014 until 2018, revisions caused images to be either orphaned or contain the old name.  In 2016, when I started at UCJEPS, there was not a specific instructions how to deal with this illustration file for a revision.  I had to figure out all of these issues via reverse engineering of all of the scripts. So, for the revisions before I came to UCJEPS and the revisions up until 2018, most species treated in revisions had problematic illustrations.  Once a name changed in a revision, there was no specific method to make that change in the text file.  If a name was no longer recognized (for example lumped into another taxon), a `#` was added to the entry so that the perl loading scripts would skip that line and it would not be added to the illustrations table.  If a name changed spelling in any way, the illustration was orphaned.  The perl script would skip that line because it would not find a terminal eflora taxon with that old name in the SQLite3 database.  So for most of this period, more illustrations were orphaned and did not appear online.  As soon as we published a few large genus revisions, people started to notice and a method to handle name changes had to be developed.
This new method entailed the creation of a `name_illus_pairs_REVISED.txt` file.   This method kept the original `name_illus_pairs.txt` file relatively intact, except for typos.  No names are changed in the original file.  Instead, for every name that is changed in a revision, the image line for the previous accepted name is marked with a `#` so it is skipped on loading from that point on.  This keeps the original image line intact for future reference.  As a revision is published, the flora project staff need to create a new version of the image that has the name change present in the illustration.  That new illustration is given a new name and added to the `REVISED` file.  The new illustration is added to a `REVISED` directory on the server. Over time, the original `name_illus_pairs.txt` will have all entries skipped.  At that time, all images will be revised and we will no longer need to use the original 2012 images in the illustrations root directory.  That is the goal.  The original images have various quality issues.  Staff now correct those issues and split some of the more complex images into separate images.  The `REVISED` file and the original are not a 1 to 1 relationship.
Since 2020, there have been several grants focused on revising all of the images from all revisions.  The staff working on these grants provide a new image to be added to the `REVISED` folder on the server.  During the revision process, I have to add these new images to the server.  I also have to add the new names to the `REVISED` file and comment out the old name in the original file.  The new names for these images are on a google sheet that is in the staff shared directory.
Special Problem 1:  Missing illustrations online when there is an entry on the revised google spreadsheet
The current process is extremely difficult and fraught with errors.  Naming is still not standardized completely.  Although there has been an effort to make these revised names follow a pattern, there are many more variants now.
I simply cannot copy the very complex google sheet and add it to the `REVISED` text file.  I only add the new entries at the bottom of the google sheet to my file for each revision.  There are several columns and I only use the file name and revised accepted name in the `REVISED` text file.  As a result, if someone make a change to any of the previous entries, that will not show up online.  
This is one source of complaints that illustrations are not showing up online.  For each revision, I have to hand re-check each and every line in the google sheet with the `REVISED` text file to make sure the entries are identical.  This takes time and I have made mistakes in the past.  Also, it is very east to mistype the file name in the google sheet and have extra spaces or other characters not present in the actual mage file name.  These extra spaces in the name or image file name causes the illustrations to be skipped.  It is nearly impossible to detect invisible special characters or extra spaces in the google sheet names when just visually inspecting each row.  Most of the time, when a user reports a missing revised illustration online, there is a special character or an extra space in the image name on the server or on this google sheet that I did not type in.  Processing the `REVISED` text file removes these characters during processing, so the names in the online table will no longer match the server image file names if these typos are present.
Future enhancements for Herbariadb
For the new version of the site Ken-ichi is working on, a UI needs to be created that allows staff to add new entries and update this revised table.  Staff will need to add those images to the server for each revision.  They will also need to add all new entries to this revised illustration table.
The problem is how to handle the images with the old file names from 2012 after a revision.  The goal is to completely replace all of the 2012 images with new versions.  We do not want old images displaying online.  If there is a original entry in the table, then it needs to be deleted from the table after a new entry is added to the revised table.  This is currently handled by erasing and reloading the table with the data from the edited text file.  This step will no longer happen, so the old data needs to be removed or checked in some what that prevents the image from displaying online.
Having a direct to table entry for all new revised illustration images will eliminate the current missing illustration problem.



### Step 6. **Updating the Media URL linkages**


**Updating CNPS rare plant linkages**

**Updating Cal-IPC weediness linkages**

**Updating SMASCH TAXON IDS text file**

**Updating the GEOJSON MAP files**

**Updating and Verifying the Flatten perl module**

**Updating eFlora Errata files**  
This has been incorporated above into the eflora\_keys update process.  If the file has been changed, the new errata file has to be copied to the end of generate\_errata.pl. Then the eflora keys loading has to be re-run.  



# This is an H1 Heading (Typically used for main titles)
## This is an H2 Heading (Major sections)
### This is an H3 Heading (Sub-sections)
#### This is an H4 Heading
##### This is an H5 Heading
###### This is an H6 Heading


Ssome useful general perl and vim scripts for modifying files:  
1\. To compare the differences in output of any two file in a html format use vimdiff:  
vimdiff  file01 file02 \-c TOhtml \-c 'w\! diff.html' \-c 'qa\!'

I use this to compare both the previous and the new eflora\_treatments file in order to actually see myself the changes people have made.  This helps me in interpreting the sanity script output.

**1\.  Preparation Steps for Full Update**  
	**1A. Check the eflora treatments file using sanity script**  
1A-1. Pull down eflora\_treatments.txt and TJM2\_Errata.txt from the Box archive.  
	\- copy it to the eflora\_database/input\_files/ directory  
	  
1A-2. Before processing the file, run the sanity checker on it.

\$ perl sanity.pl eflora\_treatments.txt \> sanity\_error\_May2018.txt

(Tiny changes, such as fixing spaces and dashes and punctuation and stuff can be fixed directly in the file. Any larger or semantic changes that would need to be errata must be brought to Nina's attention)

1A-3.  examine output and fix the problems that are not labeled as "known false positives"  New false positives DO arise and have to be added to the appropriate section of the sanity script.  These false positives cannot be fixed in any meaningful way.

NOTE: many scripts below have file data variables that need to be updated in order to use new files created from the newest eflora treatments file.  If this is not updated, then old data is passed through to the SQL tables.  This level of version control is used to compare output from previous versions in order to see if the changes are expected.  The current version and the previous version are diff'd to see changed and evaluate if the files and/or scripts have errors that are causing unexpected output.

**1B.  Update ALL synonym text files**  
NOTE:  Unfortunately, the way things are coded, in order to have the most updated hcode distribution for maps and the eFlora, one has to make a first pass refresh of the Interchange and eFlora files first.  This will update the files ICPN\_tax\_syns\_list.txt, EFLORA\_tax\_syns\_list.txt.  The third file,  
tax\_syns\_to\_check, is manually updated with all newly found Not In EFlora (NIEF) names (this one is being retired as all the names here are being added to the ICPN).  The last file is static as no new names are being added to the CCH\_nomsyn hash file (these all come from CDL\_tax\_syns\_list\_2019.txt, which was created by the long, laborious process of splitting and re-formatting that hash to a usable text list; this is also being retired as all the names are being added to the ICPN).

 changeto /Jepson\_Master/eflora/eflora\_keys/ directory.

1B-1.  Run the eflora keys update procedures under section 2A 

	There are no file date variables in this step that need to be updated.

	\-this recreates accepted\_names.out which is needed in step 1B-3 below by the script   
get\_ICPN\_synonym\_lists.pl

changeto /Jepson\_Master/eflora/eflora\_database/ directory.

1B-2.  Run the eflora database update procedures under section 2B steps 1 and 2 only.   
	\-make\_distribution\_table.pl and make\_main\_table.pl require a new version of  tid\_accepted\_DIST\_STRING\_filedate.txt and tid\_accepted\_HCODE\_filedate.txt respectively in order to populate the SQL tables with changes.  However these are not created until step 1C below.  So this first time, the file\_date variable cannot be updated.  The new  EFLORA\_tax\_syns\_list.txt,   
 accepted\_name\_list.txt and accepted\_ALL\_synonym\_list.txt need to be created at this stage by make\_synonymy\_table.pl and make\_main\_table.pl.  There is no other way to get new eFlora accepted name and synonymy changes available for make\_ICPN\_taxon\_lists and get\_HCODES without running these two scripts first.  After this step, the file\_date can be updated to the current desired upload date.

NOTE: This last step finally creates the most up-to-date EFLORA\_tax\_syns\_list.txt synonym file and the comprehensive accepted\_names.out name file needed for the creation of the synonymy files needed for  get\_HCODES . The eFlora should not be refreshed online using the files created at this early stage.  At this stage, because get\_HCODES has not been run, old HCodes are still present in the sql loading files.  However, now that the synonym files have been updated, the new HCodes can be created for any new names missing in the previous tid\_accepted\_DIST\_STRING\_filedate.txt and tid\_accepted\_HCODE\_filedate.txt files. 

changeto /Jepson\_Master/ICPN/ directory.  
1B-3.  Run sh make\_ICPN\_taxon\_lists.sh  
	1B-3-a. Runs perl get\_ICPN\_synonym\_lists.pl  
\-extracts synonym lists from ICPN/input/icpn\_current.txt  
\-output==\> ICPN\_tax\_syns\_list.txt  
			\-this is the main list for all ICPN accepted and synonyms  
			\-used by get\_all\_dist\_new.pl  
			\-not all of these names and synonyms are in the eFlora  
			\-quite a few ICPN status ranks are not in eFlora, even   
			though they may be accepted names  
		\-output=\> ICPN\_tax\_syns\_short.txt  
			\-synonyms file with only those names with an accepted name line   
			in ICPN\_current  
			\-used by ?? or primarily for reference??  
		\-output=\> IJM\_name\_list.txt  
			\-this file was used in Dick Moe's version of make\_CDL\_KML.pl,   
	            		which is used for the generation of KML Maps  
			\-there are more accepted names here than are included in the   
			 eFlora, so using this file now for this purpose is not optimal.  
			\-replaced in some versions of make\_CDL\_KML.pl with another   
			 generated file, accepted\_name\_list.txt.   
		  
		\- The eflora file, accepted\_names\_with\_tids.txt, is a large   
		  file which could be used, but a small reference file was created   
		 with all the eflora accepted name and their TID's for this use case.  
		\- The eflora file, eFlora\_name\_list\_tids.txt, is the small   
		custom file with Taxon IDs and accepted names only.  
		\-see eflora step XX for how this file is created.  
	  
\-output=\> ICPN\_status\_list.txt  
			\-this is a reference file listing all of the ICPN names and their ICPN status   
			 ranks.  This is a more comprehensive list and not one that only lists   
			species with eFlora pages (as has been generated for other files).  
	  
\-output=\> CPN\_out.txt  
			\-for checking the processed ICPN text file  
		\-output=\> IJM\_name\_list\_authors.txt  
		\-output=\> CCH2\_ICPN\_accepted\_list.csv  
		\-output=\> CCH2\_ICPN\_synonym\_list.txt  
		\-output=\> ICPN\_TJM2\_synonym\_list.txt  
		\-output=\> ICPN\_TJM\_synonym\_list.txt  
		\-output=\> ICPN\_unresolved\_list.txt  
		\-all of these taxa have no accepted names in the entry and   
		cannot be assigned one  
	  
1B-3-b. Runs perl ../Jepson-eFlora/Synonymy/REV\_nomsyn\_file\_V3.pl

\-output=\> taxon\_synonyms\_converted\_source  
			\-this is a reference file listing all of the eflora, CCH, and ICPN names   
and their ICPN status ranks.  This is a comprehensive list and not one that only lists   
			species with eFlora and ICPN taxon pages.  Eventually this will be produced above   
in the first step as all synonymy names with accepted names  will be in the ICPN.  
	\-this step is needed to attach accepted names to all applicable synonyms.    
	\-the get\_HCODE step then assigns an HCODE to all the names that have an eflora  
 accepted name. The ICPN has accepted names that are not in the eFlora for one reason   
or another.  These will never have HCODES and are skipped in later steps.

NOTE: Steps 1B-3-a and 1B-3-b are run now to create the most up-to-date synonymy files.  The final data is not uploaded to the SQL tables at this stage  The Interchange should not be refreshed online using the files created at this early stage either.    

	
	**1C. Update HCodes**  
NOTE: The file dates for tid\_accepted\_HCODE\_filedate.txt and its variants are assigned to the todays date and not a manual assignment.  This is on purpose.  Too many times in the past flatten was changed, thereby changing hexcode of many taxa.  However, old tid files were often used by mistake for various reasons in the coding of the predecessors to the scripts in get\_HCODES.  1 day is enough time to make a new upload of the eflora using the current day's version of these tid Hcode files. Having this date limited causes the script to immediately stop, forcing the user to remember to do previous steps completely and create a new tid HCODE file for the current day's run.  In this way out of date or erroneous older HCODES are not passed on to the website mistakenly because the user forgot to do one of these earlier steps completely.  
An example of this is that in step 2B-6, make\_distribution\_table.pl, prints to the screen multiple problem exception lines.  These may or may not be a problem.  Missing HCODES are also printed.  Before going onward, the user needs to check and resolve these issues in order for a map to be produced for these taxa.  It may take one or more days to correct these issues.  By the time flatten has been updated with new exceptions, the tid HCODES files have expired.  This forces the user to re-do this process from the start in order to recapture the new dist strings if the eflora\_treatments file has been modified and recapture the hcodes if flatten has been modified, which will change the hcodes present in the new tid HCODE files for potentially one or more taxa

changeto /Jepson\_Master/eflora/YELLOW\_FLAGGING/ directory.  
   
1C-1.  Run get\_HCODES.sh    
	echo "Finding DIST Strings for terminal taxa......"  
\!c-1-a. Runs perl get\_DIST\_STRINGS.pl  
		\-Finds DIST Strings for terminal taxa in the eflora file:

\-output==\> tid\_accepted\_HCODE\_filedate.txt  
\-this is the main list for all tids versus accepted names and HCodes		  
	\-output==\> tid\_accepted\_DIST\_STRING\_filedate.txt  
\-same as above but it has the text distribution strings you can use for verifying if flatten.md parsed the distribution as expected  
	\-output==\> tnoan\_accepted\_DIST\_STRING\_filedate.txt  
\-same as above but the first field is the "Taxon No Author Name" synonym name instead of the taxon ID (tid)  
	\-output==\> tnoan\_accepted\_HCODE\_filedate.txt  
		\-same thing as above but with HCODES  
	Various scripts across the UCJEPS website have used TID's and others the TNOAN "stripped" taxon name.. It has been wholly inconsistent and I have worked to make it TIDS only in the MariaDB SQL versions because the TID's are the primary keys in the table used in queries and not the text name.

NOTE:  Dick Moe's original Hcode process was broken from 2014 through 2018\.  The current get\_HCODES.sh cannot be run automatically.  Each script needs some pre-loading manual file data updating.  Although not ideal, the latest version is as close to a  completely fool-proof method as I have been able to develop.  The critical link in Dick's process used to be a hash file, nomsyn\_hcode\_hash, which was created by make\_nomsyn\_hcode.pl (now retired).  This script had not been updated since 2012-ish and used a hash file called "bioregion.hcode6".  This file also has not been updated since 2012-ish.  Also, how to recreate or update it was never documented.  There was no way to check if new data was successfully being passed on from one step to another.  Often, old data kept appearing in the output, no matter what eflora\_treatments file version was being used.  Part of this is that different files in different directories were made to do this over a decade without any standardization.  David Baxter never took steps to fix the duplication of resources in the various directories.  Instead, David setup an alternate process on the cynips server, which attached the yellow flag field to CDL\_DBM (this is the old has version of CCH, now retired) using the script "get\_all\_dist.pl"  This script has a number of versions depending if David ran it on Annie or on the local BIM or Herbaria4 (the now retired dev server machine that was in my office in 2016).  Unfortunately, all versions created a slightly different HCODE hash file.  Sometimes a text file of the HCODE versus the taxon name was used to patch the problem of the outdated "bioregion.hcode6" hash file.  One can definitely say Versioning has essentially been broken since 2014\.  This versioning problem created instances of phantom yellow flags with jepson regions assigned to taxa that were not present in the distribution strings in the eflora.  These phantoms could not be resolved between the eflora and CCH, depending on how the database was updated or what HCODE file was used.  Sometimes the maps on the right in the eFlora had different yellow flag regions than the habitat map on the left.    
	It took me most of 2018  to create a primitive version that mostly fixed these issues.  The current process was further refined and developed during the pandemic in 2020-2022.  The version in use now  is not perfect, but it is a step in the right direction.  As a further step toward correcting this widespread critical problem, multiple perl scripts that do different steps of the process have been slowly created.  It produces one version, all in the same directory,  of the files needed by all synonymy and Hcode processes.

1C-1 Addendum**. A Primer on the HCodes (distCodes or Hex Codes)**  
The perl module flatten.pm (Modules directory) has functions which take the bioregion distribution strings as written in the eFlora raw file, and translates it to an array of 1's and 0's representing presence and absence in 35 bioregions. The code positions correspond to the bioregions as follows (zero-indexed):

| 0 | CCo |
| :---- | :---- |
| 1 | CaRF |
| 2 | CaRH |
| 3 | n ChI |
| 4 | s ChI |
| 5 | DMoj |
| 6 | DMtns |
| 7 | DSon |
| 8 | KR |
| 9 | MP |
| 10 | NCo |
| 11 | NCoRH |
| 12 | NCoRI |
| 13 | NCoRO |
| 14 | PR |
| 15 | SCo |
| 16 | SCoRI |
| 17 | SCoRO |
| 18 | SNE |
| 19 | n SNF |
| 20 | c SNF |
| 21 | s SNF |
| 22 | n SNH |
| 23 | c SNH |
| 24 | s SNH |
| 25 | ScV |
| 26 | SnBr |
| 27 | SnFrB |
| 28 | SnGb |
| 29 | SnJV |
| 30 | SnJt |
| 31 | Teh |
| 32 | WTR |
| 33 | W\&I |
| 34 | Wrn |

Example: Calochortus albus  
bioregion string: s CaRF, n\&c SN, CW, n ChI, TR, PR  
PR \= PR exc SnJt, SnJt  
TR \= WTR, SnGb, SnBr  
n\&c SN \= n SNF, c SNF, n SNH, c SNH,  
CW \= CCo, SnFrB, SCoRI, SCoRO  
bioregions included: 0,1,3,14,16,17,19,20,22,23,26,27,28,30,32  
binary representation: 11010000000000101101101100111010100  
flatten.pm also has a subroutine called "get\_hcode", which encodes the 35 binary character string into a shorter hexidecimal representation (hcode \= hexidecimal code).   
The gif maps on the ICPN and the eFlora pages use the hcode to determine which sections should be coloured in.  
C. albus hex representation: 0b40db5c01  
Dick's 2012 version of the eFlora passes this hcode value along somehow that David never figured out.  
David's 2015 version translates the bioregion string into the hcode at the very beginning of the process. When the eFlora raw file is parsed out and loaded into the SQLite database, the bioregion information is recorded twice: one field holds the original bioregion string, to be displayed for humans to read; the other holds the hcode which is fed straight to the gif map scripts  
The ICPN and the eflora use gif-drawing scripts to fill in the geographic distributions on the state map. draw\_jmap.pl (smaller version) and the eflora page uses new\_jmap.pl. new\_jmap.pl can take a URL variable "no\_legend=1" to hide the legend.

**2\. Updating the eFlora**  
	**2A. Updating eFlora Keys**   
changeto /Jepson\_Master/eflora/eflora\_keys/ directory.	  
**(done before updating the database, especially if any keys were changed)**  
NOTE: The new version of these steps takes into account that a glossary expansion happens that tags keyword found in the glossary then attaches html links that define the keywords using text in the glossary plus images of morphology.  These are all attached to the text file of the keys.

 	There are no file date variables in this step that need to be updated.

2A-1. Run sh make\_eflora\_keys.sh  
	\- if the ICPN has changed, run an Interchange update first before the   
	  eFlora  
	\- this formats the species keys and creates other files not made in the   
 	  next section  
	\- key are expanded using 'expand\_gloss\_new.pl' whenever the   
	  glossary is updated.    
	2A-1-a. Runs format\_for\_i.pl  
		\-output==\>  IJM.hash  
			\-the old eflora hash database, depreciated, however is still   
			 created because some parts of the site may still use this file   
			 for hidden tasks.  
		  
		\-output==\>  IJM\_key.hash  
			\-the eflora key hash database, now retired

		\-output==\>  IJM\_sequence.txt  
			\-used by the eflora database script make\_taxonomy.pl   
			\-the second most important file this script creates..    
NOTE: The eFlora has to be refreshed before new data can be found online, but it requires some datafiles from the ICPN.  Refresh eflora keys and eflora database to create new synonymy files.  Then refresh ICPN again and load that version online. Then Finally, refresh the eflora keys and database for a second time, then load that version online.  There is currently no work around for this versioning loop error.  Many inconsistency errors in the ICPN and eFlora are due to not refreshing the files in this order.  
	2A-1-b. Runs gloss\_subs\_expanded\_family\_keys.pl  
	2A-1-c. Runs gloss\_subs\_expanded\_keys.pl  
	2A-1-d. Runs format\_family\_key.pl  
2A-1-e. Runs make\_family\_group\_keys.pl  
	2A-1-f. Runs generate\_errata.pl  
2A-1-g. Runs various keybase scripts that need all to be recoded for the new version of keybase (skipped currently)  
	2A-1-h. Runs get\_summary\_stats.pl  
	2A-1-i. Runs make\_toc\_page.pl  
	

	**2B. Updating eFlora Database**   
changeto /Jepson\_Master/eflora/eflora\_database/ directory.

2B-1. Run make\_main\_table.pl

\$file\_date and \$load\_date has to be manually edited before running this script.  

		\-output==\>  load\_eflora\_main.sql  
			\-upload to MariaDB  
		\-output==\>  accepted\_name\_list.txt  
			\-used by synonymy script  
		\-output==\>  accepted\_ALL\_synonym\_list.txt  
\-used by synonymy script, 

\-accepted\_name\_list.txt and accepted\_ALL\_synonym\_list.txt  
had file\_date added in the past, but it is just not possible to date-version this file.   
 It has to be accessible during the first run by the next script and by the  
	  
2B-2. Run  make\_synonymy\_table.pl

\$file\_date and \$load\_date has to be manually edited before running this script.  

		This needs accepted\_name\_list.txt from step 1 above.  
			\-eFlora accepted names list

		\-output==\>  load\_eflora\_synonymy\_table.sql  
			\-upload to MariaDB  
\-output==\>  EFLORA\_tax\_syns\_list.txt  
			\-eFlora accepted names and distribution strings needed for get\_HCODES.sh		  
\-output==\>  EFLORA\_tax\_syns\_list.txt  
			\-eFlora accepted names and synonyms list  
		\-output==\>  EFLORA\_tax\_syns\_list.txt  
			\-eFlora names in the text and notes that are misapplied  
			\-names no longer to be added as synonyms, although they   
			used to be in previous versions, causing errors.  
		\-output==\> eFlora accepted names and synonyms lists for external portals like CCH2

2B-3. Run make\_keys\_table.pl

\$load\_date has to be manually edited before running this script.  

		\-input==\>  eflora\_keys/output/eflora\_keys\_expanded.html  
			\-read here and converted  
\-step 1 output==\>  eflora\_keys\_expanded\_combined.txt  
			\-upload to MariaDB  
		\-step 2 input==\>  eflora\_keys/output/eflora\_keys\_expanded\_combined.txt  
			\-read here and converted  
\-output==\>  load\_eflora\_keys.sql  
			\-upload to MariaDB

2B-4. Run make\_illustration\_table.pl

\$load\_date has to be manually edited before running this script.  

		\-output==\>  load\_eflora\_illustrations.sql  
			\-upload to MariaDB  
2B-5. Run make\_taxonomy\_table.pl

 \$load\_date has to be manually edited before running this script.  

		\-output==\>  load\_eflora\_taxonomy.sql  
			\-upload to MariaDB

2B-6. Run make\_distribution\_table.pl

\$file\_date and \$load\_date has to be manually edited before running this script.  

		\-input==\>  YELLOW\_FLAGGING/output/tid\_accepted\_HCODE\_file\_date.txt  
			\-read here and converted  
			\-the eflora distribution table needs the Bioreg Dist string converted to hexadecimal  
\-input==\>  flatten.pm  
\-converts variable Jepson region distributions to standardized, ordered list.  Each region on the list is given a 1 and the regions missing from the list are given a 0\.  The binary list is converted to hexadecimal in this script and output to the database via the script below. (see **A Primer on the HCodes above for a more complete description).**  
NOTE: if there are any distribution changes in the eflora treatments file, they will not be passed down the first run.  The first run changes synonymy and accepted names and adds the new distribution codes to eflora\_database/output/EFLORA\_accepted\_dist.txt.  However this first run reads from tid\_accepted\_HCODE\_file\_date.txt, which is from the last full load.  In order to update this file, you have to run all the eflora steps here, then run YELLOW\_FLAGGING/get\_HCODES.sh.  This run harvests all the synonymy from ICPN, CCH, and eFlora, converts the newest accepted name text dist strings to hex codes (HCODE), then attaches a hcode to all of the synonyms  and  accepted names. tid\_accepted\_HCODE\_file\_date.txt has the synonym taxon ID's for linking to various data records, the eflora accepted name, and the HCODE.  After running this, you have to reload all of the eflora to get the following output to have the correct, new eflora distributions.

\-output==\>  load\_eflora\_distributions.sql  
			\-upload to MariaDB
