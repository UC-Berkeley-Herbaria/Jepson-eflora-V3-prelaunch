#!/usr/bin/perl

#adds an S to each of the file names in the directory before the extension
#first test this
#for f in *.JPG; do
#    filename="${f%.*}"
#    extension="${f##*.}"
#    echo "mv -- \"$f\" \"${filename}_S.${extension}\""
#done

#this does the change permanently
#for f in *.JPG; do
#    filename="${f%.*}"
#    extension="${f##*.}"
#    mv -- "$f" "${filename}_S.${extension}"
#done

#the _S is to indicate the unique zoomed in JPG version of the label
#this was made for fungi only and no other major group
#it was unnecessary and created a much larger burden of image processing
#for staff, students and for me later on to have to import two versions of images
#when the original can just be zoomed in to see the label.
#some fungi CR2's have multiple specimens placed on a sheet in order to save time
#this was also not recommended since when students zoomed in to crop
#a closer image for the small version of each of these multiples, 
#the barcode was often cut out of the zoomed in image.
#other times the barcode is visible but the original stamped accession is not
#and it is impossible to determin if the barcode is mistyped if the original
#stamp is not visible in the image in the case of duplicates, which there are many hundreds
#found between fungi and vascular plants

use strict;
#use warnings;
use File::Copy;
use File::Spec::Functions qw(catfile);
use File::Path qw(make_path);
use File::Find;
use File::Basename;

my $date_dir = "2025DEC05"; #directory date of the unzipped file, change when new upload is unzipped
my $filedate = "2026APR07";

# Define paths

my $solr_file="data-files/".$date_dir."/4solr.ucjeps.public.csv";


my $source_dir = '/Volumes/130710/Images_to_LOAD/for-processing';
my $destination_dir = '/Volumes/130710/Images_to_LOAD/FUNGI-JPG';
my $list_file = 'IMAGE-PROCESSING-LOGS/fungi-JPG-to-copy-'.$filedate.'.txt';

my $IMGfile = 'multimedia.csv';
my $OCCfile = 'occurrences.csv';


# Define the output file name
my $output_file = 'MYCOPORTAL-JPG-FOR-CSPACE-'.$filedate.'.txt';


# Open the output file for writing
open(my $fh, '>', $output_file) or die "Could not open file '$output_file' $!";
print "Writing file list to $output_file...\n";

# Use File::Find to traverse the directory tree
find( sub {
    # Check if the current item is a file
    if (-f $_) {
        # Extract just the filename from the full path $File::Find::name
        my $filename = basename($File::Find::name);
        # Print the filename to the output file handle
        print $fh "$filename\n";
    }
}, $external_drive_path);

# Close the output file
close($fh);

print "Done. The list of files has been saved to $output_file.\n";

my %BLOB;
my $blobNULL;

open(IN, "$OCCfile") || die;
while(<IN>){
	chomp;

        if ($. == 1){	#activate if need to skip header lines
			next;
		}
	 
	my @OCC_fields=split(/\t/,$_,100);

#The number of fields in the solr core changes over time as more fields are added
#however the image_blob field has always been last, and csid should remain in position [1]
	my $id = $OCC_fields[2];
	my $solr_csid = $OCC_fields[1];
	my $solr_group=$OCC_fields[5];
	my $solr_blob = $OCC_fields[$#solr_fields];

	my $solr_oth=$OCC_fields[50];
	my $solr_name=$OCC_fields[3];
	my $update=$OCC_fields[35];

	if ( ($solr_group =~ m/^FUN/i) || ($solr_name =~ m/^Fungi, skeletal not databased/) ){
	#for these two categories, we want to load the smaller JPG as
	#a media only file using the BMU
	#then use a text file in csv-import tool to associate it with a catalog record


		if ($solr_blob =~ m/^ *$/){
			++$blobNULL;
			$BLOB{$id} = "collectionobjects\t".$id."\tmedia\t".$id."\t".$solr_group."\t".$solr_name."\t";

#item1_type,item1_id,item2_type,item2_id,ERR: mapper
#collectionobjects,UC974369,media,UC974369

		}
	}
}
close(IN);


open(IN, "$IMG_file") || die;
while(<IN>){
	chomp;

        if ($. == 1){	#activate if need to skip header lines
			next;
		}
	 
	my @solr_fields=split(/\t/,$_,100);

#The number of fields in the solr core changes over time as more fields are added
#however the image_blob field has always been last, and csid should remain in position [1]
	my $id = $solr_fields[2];
	my $solr_csid = $solr_fields[1];
	my $solr_group=$solr_fields[5];
	my $solr_blob = $solr_fields[$#solr_fields];

	my $solr_oth=$solr_fields[50];
	my $solr_name=$solr_fields[3];
	my $update=$solr_fields[35];

	if ( ($solr_group =~ m/^FUN/i) || ($solr_name =~ m/^Fungi, skeletal not databased/) ){
	#for these two categories, we want to load the smaller JPG as
	#a media only file using the BMU
	#then use a text file in csv-import tool to associate it with a catalog record


		if ($solr_blob =~ m/^ *$/){
			++$blobNULL;
			$BLOB{$id} = "collectionobjects\t".$id."\tmedia\t".$id."\t".$solr_group."\t".$solr_name."\t";

#item1_type,item1_id,item2_type,item2_id,ERR: mapper
#collectionobjects,UC974369,media,UC974369

		}
	}
}
close(IN);


open(IN, "$solr_file") || die;
while(<IN>){
	chomp;

        if ($. == 1){	#activate if need to skip header lines
			next;
		}
	 
	my @solr_fields=split(/\t/,$_,100);

#The number of fields in the solr core changes over time as more fields are added
#however the image_blob field has always been last, and csid should remain in position [1]
	my $id = $solr_fields[2];
	my $solr_csid = $solr_fields[1];
	my $solr_group=$solr_fields[5];
	my $solr_blob = $solr_fields[$#solr_fields];

	my $solr_oth=$solr_fields[50];
	my $solr_name=$solr_fields[3];
	my $update=$solr_fields[35];

	if ( ($solr_group =~ m/^FUN/i) || ($solr_name =~ m/^Fungi, skeletal not databased/) ){
	#for these two categories, we want to load the smaller JPG as
	#a media only file using the BMU
	#then use a text file in csv-import tool to associate it with a catalog record


		if ($solr_blob =~ m/^ *$/){
			++$blobNULL;
			$BLOB{$id} = "collectionobjects\t".$id."\tmedia\t".$id."\t".$solr_group."\t".$solr_name."\t";

#item1_type,item1_id,item2_type,item2_id,ERR: mapper
#collectionobjects,UC974369,media,UC974369

		}
	}
}
close(IN);



my $found;
my $catnum;
# Open the list file for reading
open($fh, '<', $list_file) or die 'Cannot open list file'.$list_file.': '.$!;


# Process each filename in the list
while (my $filename = <$fh>) {
		chomp($filename); # Remove trailing newline character
		next if $filename =~ /^\s*$/; # Skip empty lines
		next if $filename =~ /^\..*/; #skip hidden files like .DS_Store

		my $source_path = catfile($source_dir, $filename);
		my $destination_path = catfile($destination_dir, $filename);

#we only want to copy filenames that do not have image BLOB's in CSpace
#first we need to convert file names to catalog numbers only without
#additonal suffix or file extension characters

	if ($filename =~ m/(UC|JEPS|GOD)([0-9]+)( *| +\d+|-\d+| [A-Za-z]+|_[0-9A-Za-z]+|-[A-Za-z]+)(\.JPG)$/i){
		$catnum = $1.$2;
	}

#if the catnum is not null
	if ($catnum ne "") {
#find only the records with BLOBS that are empty in CSpace
		if ($BLOB{$catnum} ne "") {
			print OUT $BLOB{$catnum}.$filename."\n";

				if (copy($source_path, $destination_path)) {
					print "Copied: $filename\n";
				} else {
					warn "Failed to copy $filename to $destination_dir: $!\n";
				}
				
		}
		else{
			++$found;
		}
	}
	else{
		print "BAD FILENAME-->".$filename."\n";
	}
}

close($fh);
print "Script finished.\n";

print "Filenames either found or improperly formatted:".$found."\n";