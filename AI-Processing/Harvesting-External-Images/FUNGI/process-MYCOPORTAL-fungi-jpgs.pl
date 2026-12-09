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

my $date_dir = "2026MAY09"; #directory date of the unzipped file, change when new upload is unzipped
#my $date_dir = "2025DEC05"; #directory date of the unzipped file, change when new upload is unzipped
my $filedate = "2026APR07";

# Define paths

my $solr_file="../../data-files/".$date_dir."/4solr.ucjeps.public.csv";


#my $source_dir = '/Volumes/130710/Images_to_LOAD/MYCOPORTAL-S-JPG-FOR-BMU/FUNGI-2026APR07/downloaded_jpgs/LOAD/';
#my $destination_dir = '/Volumes/130710/Images_to_LOAD/MYCOPORTAL-S-JPG-FOR-BMU/';

my $IMGfile = 'multimedia.csv';
my $OCCfile = 'occurrences.csv';
my $LISTfile = 'success.txt';


# Define the output file name
my $output_file = 'MYCOPORTAL-JPG-FOR-CSPACE-'.$filedate.'.txt';

open my $BAD_FH, ">:utf8", "MYCOPORTAL_MAJOR-GROUP-NOT-FUNGI-CSPACE-".$filedate.".txt";

open my $BMU_FH, ">:utf8", "input/ForBMU.txt";
open my $DUP_FH, ">:utf8", "input/dup.txt";
open my $NEW_FH, ">:utf8", "input/new.txt";
open my $MAN_FH, ">:utf8", "input/manual.txt";


my %BLOB;
my %BADDUP;
my %BADMG;
my %OCC;
my %ORIG;
my %TAX;
my %URL;
my %FILENAME;
my %OCC_URL;
my $blobNULL;
my %FOUND;
my ($recNOTENULL,$IMG_file,$f,$x,$d,$b);


open(IN, "$IMGfile") || die;
while(<IN>){
	chomp;

        if ($. == 1){	#activate if need to skip header lines
			next;
		}
	 
	my @m_fields=split(/,/,$_,100);

#coreid,identifier,accessURI,

	my $coreid = $m_fields[0];
	my $ID = $m_fields[1];
	my $accessURI=$m_fields[2];

		print "URL FOUND-->".$accessURI."\n" if m/UC653826/;

		my $orig_file = $accessURI;
			$orig_file =~ s/^https:\/\/.+\/([^\/]+)(\.jpg|\.jpeg|\.JPG)$/$1$2/ig;
	
		my $file = $orig_file;


		print "FILE FOUND-->".$file."\n" if m/UC653826/;

	$file =~ s/_lg\.jpg$/_S/ig;
	$file =~ s/_lg\.jpeg$/_S/ig;
	$file =~ s/\.jpeg$/_S/ig;
	$file =~ s/\.jpg$/_S/ig;

		print "AFTER STRIP-->".$file."\n" if m/UC653826/;

	
		if( ($file !~ m/^ *$/) && ($coreid !~ m/^ *$/) ){
			$FILENAME{$coreid} = $file;
			$FOUND{$file} = $coreid;
			$ORIG{$orig_file} = $accessURI;
			$URL{$coreid} = $accessURI;
		}

}
close(IN);
#die;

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
	my $solr_group=$solr_fields[7];
	my $solr_blob = $solr_fields[$#solr_fields];

	my $solr_oth=$solr_fields[50];
	my $solr_name=$solr_fields[3];
	my $update=$solr_fields[35];

my $new_name = $TAX{$id};
my $orig_url = $OCC_URL{$id};

#in CSPACE the orig accession information will be the same
#no matter ow many different file names there are with urls

	if ($solr_group eq ""){
		#print $id."-->NOMAJOR==>".$solr_name."\n" if m/UC653826/;
		#$BLOB{$id} = "NEED MAJOR GROUP\t".$id."\tCSPACE NAME:".$solr_name."\tMAJOR:".$solr_group."\tPORTAL NAME".$new_name."\t";
		$BLOB{$id} = "NEED MAJOR GROUP\t".$id."\tCSPACE NAME:".$solr_name."\tMAJOR:".$solr_group."\tPORTAL NAME".$new_name;

	} else {
		#print $id."-->".$solr_group."==>".$solr_name."\n";
		$BADMG{$id} = "BAD MAJOR GROUP\t".$id."\tCSPACE NAME:".$solr_name."\tMAJOR:".$solr_group."\tPORTAL NAME".$new_name;

	}


  if ( ($solr_group =~ m/^Fungi$/i) || ($solr_name =~ m/^Fungi, skeletal not databased/) ){
	#for these two categories, we want to load the smaller JPG as
	#a media only file using the BMU
	#then use a text file in csv-import tool to associate it with a catalog record

		#print $id."-->".$solr_blob."==>".$solr_name."\n" if m/UC653826/;


	if($id =~ m/^(UC\d+) (DUP|BAD)/i){
		#print "PROBLEM ACC DUP FOUND-->".$id."\n";
		my $temp = $1;
		$BADDUP{$temp} = "collectionobjects\t".$id."\t".$solr_blob."\t".$solr_group."\t".$solr_name;
		#print $id."-->1==>".$solr_name."\n" if m/UC653826/;

	} else {
		if ($solr_blob =~ m/^ *$/){
			++$blobNULL;
			#$BLOB{$id} = "collectionobjects\t".$id."\t".$solr_blob."\t".$solr_group."\t".$new_name."\t";
			#print $id."-->3==>".$solr_name."\n" if m/UC653826/;
			$BLOB{$id} = "ADD MEDIA\t".$id."\t".$solr_group."\t".$solr_name;

		} else {
			#$BLOB{$id} = "collectionobjects\t".$id."\t".$solr_blob."\t".$solr_group."\t".$new_name."\t";
			#print $id."-->5==>".$solr_name."\n" if m/UC653826/;
			$BLOB{$id} = "CHECK MEDIA\t".$id."\t".$solr_group."\t".$solr_name;

		}
#item1_type,item1_id,item2_type,item2_id,ERR: mapper
#collectionobjects,UC974369,media,UC974369
	}
  }


}
close(IN);
#die;


open(IN, "$OCCfile") || die;
while(<IN>){
	chomp;

#id,institutionCode,collectionCode,ownerInstitutionCode,basisOfRecord,occurrenceID,catalogNumber,otherCatalogNumbers,higherClassification,kingdom,phylum,class,order,family,scientificName,taxonID,scientificNameAuthorship,genus,subgenus,specificEpithet,
        if ($. == 1){	#activate if need to skip header lines
			next;
		}
	 
	my @o_fields=split(/,/,$_,100);

#The number of fields in the solr core changes over time as more fields are added
#however the image_blob field has always been last, and csid should remain in position [1]
	my $id = $o_fields[0];
	my $acc = uc($o_fields[6]);

	my $name = $o_fields[14];
		$name =~ s/"//g;

	my $fileName = $FILENAME{$id};

	my $lgURL=$URL{$id};

	my $LST = $BLOB{$acc};

	my $DUP = $BADDUP{$acc};
	my $BAD = $BADMG{$acc};


	if ($LST ne "") {
		#print $fileName."==>".$LST."\n";
			#print $BAD_FH "FINAL LST FOUND-->".$LST."\n";

			if ($lgURL ne "") {
				++$f;
				print $LST."\t".$fileName."\t".$acc."\t".$name."\t".$lgURL."\n";
				print $BMU_FH $LST."\t".$fileName."\t".$acc."\t".$name."\t".$lgURL."\n";
			}
	}
	else{
		if ($DUP ne "") {
			#print $BAD_FH "MANUALLY ADD->".$DUP."\n";

			if ($lgURL ne "") {
				++$d;
				print $DUP."\t".$fileName."\t".$acc."\t".$name."\t".$lgURL."\n";
				print $DUP_FH $DUP."\t".$fileName."\t".$acc."\t".$name."\t".$lgURL."\n";
			}

		} else {
			if ($BAD ne "") {
				#print $fileName."==>".$BAD."\n";
				#print $BAD_FH "DUPLICATE ACC FOUND-->".$BAD."\n";

				if ($lgURL ne "") {
					++$b;
					#print $BAD."\t".$fileName."\t".$acc."\t".$name."\t".$lgURL."\n";
					print $MAN_FH $BAD."\t".$fileName."\t".$acc."\t".$name."\t".$lgURL."\n";
				}

			} else {
				#print "MISSING FILENAME\t".$fileName."\t".$acc."\t".$name."\t".$lgURL."\n";
				if ($lgURL ne "") {
					++$x;
					#print "MISSING FILENAME\t".$fileName."\t".$acc."\t".$name."\t".$lgURL."\n";
					print $NEW_FH "MISSING FILENAME\t".$fileName."\t".$acc."\t".$name."\t".$lgURL."\n";
				}

			}
		}
	}
}
close(IN);
#die;



print "Script finished.\n";

print "FUNGI accesion linked to non-FUNGI in CSpace: ".$b."\n";
print "FUNGI accesion without BLOBS: ".$blobNULL."\n";

print "Filename still missing, possibly new: ".$x."\n";
print "Filename DUPS, need manually added: ".$d."\n";
print "Filenames found: ".$f."\n";