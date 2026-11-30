
use strict;
use warnings;
use autodie; # Automatically handles "die if file not found"
use File::Path qw(make_path); # Needed to create directories automatically

my $found1 = 0;
my $found2 = 0;
my $found3 = 0;
my $found4 = 0;
my $found5 = 0;
my $found6 = 0;
my $keyCode = 99999999999;


my $uploadDate = "2026OCT";
my ($title,$date,$rev,$url,$auth);
my %stats;

my %FOUND;
my $filename = 'input/keybase-file-names.txt';

my $keysfile = 'keybase/upload-'.$uploadDate.'/keys.tsv';

open(my $key_fh,  '>>:utf8', $keysfile);

#print $key_fh "id\tcreated_at\tupdated_at\ttitle\tauthor\tdescription\titem\tspatial\tremarks\tsource_id\tcreated_by\tupdated_by\tkey_file\n";

my $sourcesfile = 'keybase/upload-'.$uploadDate.'/sources.tsv';

open(my $src_fh,  '>>:utf8', $sourcesfile);

#print $src_fh "id\tauthor\tyear\ttitle\tcollection_authors\tcollection_title\tedition\tseries\tvolume\tpart\tpublisher\tplace_of_publication\tpages\turl\n";


open(my $fh, '<:utf8', $filename);

while (my $line = <$fh>) {
    chomp $line;
    
    # Skip empty lines
    next unless $line =~ /\S/;
    
    # Trim whitespace just in case
    $line =~ s/^\s+|\s+$//g;
    
    if ($line =~ m/^key-(\d+)-([^.]+\.tsv)/){
    	my $keyCode=$1;
    	my $keyName=$2;
    	$FOUND{$keyName}=$keyCode;
    }
}
close($fh);


#open (my $FAM, ">keybase/keybase_keys_families_processed.txt");
#open (my $GEN, ">keybase/keybase_keys_genera_processed.txt");
open (my $SPE, ">keybase/keybase_keys_species_processed.txt");
#open (GGR, ">keybase/keybase_keys_genus_groups_processed.txt");
#open (FGR, ">keybase/keybase_keys_family_groups_processed.txt");
#open (UNA, ">keybase/keybase_keys_unabridged_processed.txt");
#open (KGR, ">keybase/keybase_keys_key_to_groups_processed.txt");

    # localizing $/ protects the rest of your script from this custom separator
    local $/ = '##########END OF KEY';

#OPEN THE RAW FILE
my $treatments="keybase/keybase_keys_species.txt";


	open(my $IN_FH,$treatments);
#STORE THE FILE IN AN ARRAY, ONE PARAGRAPH PER ELEMENT
	my @all_pars=(<$IN_FH>);

	foreach my $j (0 .. $#all_pars){

	#print "After: $all_pars[$j]\n";
	


$all_pars[$j] =~ s/##########END OF KEY/\n/;

}


	print $SPE join("##########END OF KEY",@all_pars);


close($IN_FH);
close($SPE);




# Define paths
my $input_file  = "keybase/keybase_keys_species_processed.txt";
my $output_dir  = "keybase/upload-" . $uploadDate;

# Create the output directory if it doesn't already exist
make_path($output_dir) unless -d $output_dir;

# Set input record separator to '##########END OF KEY')
local $/ = "##########END OF KEY";

open(my $IN,  "<", $input_file)  or die "Could not open $input_file: $!";
open(my $OUT, ">", "keybase/pre-match-spe") or die "Could not open pre-match-gen: $!";


while ( my $block = <$IN> ) {
    ++$found1;
    print "DEBUG: Read block $found1 (Length: " . length($block) . " chars)\n";


    # Your custom formatting function (assumed to be defined elsewhere in your script)
    $block =~ s/"//g; #interferes with formatting
    
        #unlike others, the name of the depends on the rank and the rank is not included in the key title
        #have to find a terminal and extract that for the title
        #at this point the first terminal genus-species name should be the name of the key
        #and there should not be any mixed var. subsp. keys., except maybe Rosa?
    if ( $block =~ m/^(Varieties|Subspecies) of ([A-Z][a-z]+)/g ) {
		++$found4;
		my $outputType = $1;
		my $output_name = lc($outputType) . "-of-" . lc($2) . ".tsv";
		my $temp = $2;
		print " -> MATCHED! Target file: $output_name\n";


			if ($block =~ m/TI:(.+)\n/){
				$title = $1;
			} else {
				$title = $temp." ".$outputType." Key to California Plants";
			}

			if ($block =~ m/AU:(.+)\n/){
				$auth = $1;
			} else {
				$auth = "";
			}

			if ($block =~ m/RV:(.+)\n/){
				$rev = $1;
			} else {
				$rev = "";
			}

			if ($block =~ m/DT:(.+)\n/){
				$date = $1;
			} else {
				$date = "";
			}

		my $desc = "Key to all ".$outputType." of ".$temp;

    	if ($block =~ m/\n[A-Z][a-z]+\s+[a-z-]+\t(\d+)\t/g ) {
			$url = "https://herbariadb.berkeley.edu/eflora/eflora_display.php?tid=".$1;
		} else {
			$url = "";
		}

    	my $keyCode = $FOUND{$output_name};
		#key-3281-genera-of-typhaceae.tsv

		if( ($keyCode !~ m/^\d+$/) || ($keyCode eq "") ){
			++$found5;
			print "==>WARNING: New KEY not found on 2024 Keybase list.\n";
			print "NEW OUTPUT-->".$output_name."\n";
			print "NEW TITLE-->".$title."\n\n";
			my $key_name = "key-NEW-".$output_name;
			#$block =~ s/^(Varieties|Subspecies).+\n/from\tstatement\tto\tshortcut\n/g;
			#remove the title, it is being added to the file name and replace with the table field header

			if ($block =~ m/^(Varieties|Subspecies) ([A-Z][a-z]+\s[a-z-]+)/){
				#my $add = $1;
				#my $temp = $desc;
				#$desc = $temp.": ".$add;
				$desc = "Key to all ".$1." of ".$2;
			}
			#add the full description, if present
#NEED FIXED
#id	created_at	updated_at	title	author	description	item	spatial	remarks	source_id	created_by	updated_by	key_file
#this needs to be output to the keys.tsv table
#3854	"2015-04-01 17:04:32"	"2019-11-07 10:52:27"	"Key to Family Groups"		"Key to Family Groups"	Equisetopsida	California			dbaxter@berkeley.edu	niels.klazenga@rbg.vic.gov.au	key-3854-key-to-family-groups.tsv
#3863	"2014-09-23 08:43:46"	"2014-09-23 08:43:46"	"Family Group 8"			"Family Group 8"	California			dbaxter@berkeley.edu	dbaxter@berkeley.edu	key-3863-family-group-8.tsv
			print {$key_fh} "999999999999\t\"2026-10-01 12:12:12\"\t\"2026-10-10 12:12:12\"\t\"" .$title. "\"\t\"" .$auth. "\"\t\"" .$desc. "\"\t\tCalifornia\t\t\tjason_alexander\@berkeley.edu\tjason_alexander\@berkeley.edu\t".$key_name."\n";

#id	author	year	title	collection_authors	collection_title	edition	series	volume	part	publisher	place_of_publication	pages	url
#4040	"J. Robert Haller, Nancy J. Vivrette, & James R. Griffin "	2012	Abies	"Jepson Flora Project (eds.)"	"Jepson eFlora, http://ucjeps.berkeley.edu/eflora/eflora_display.php?tid=10025, accessed on January 07, 2020"								
			print {$src_fh} "999999999999\t\"" .$auth. "\"\t".$date."\t\"" .$title. "\"\t\"Jepson Flora Project (eds.)\"\t\"Jepson eFlora\"\t\"" .$rev. "\"\t\t\t\t\t\"University of California, Berkeley\"\t\t".$url."\n";


			close($OUT);
			open($OUT, ">", "keybase/new-2026OCT/$key_name") or die "Could not open $key_name: $!";
		} else {
			++$found6;
			my $key_name = "key-".$keyCode."-".$output_name;
			#$block =~ s/^[A-Za-z]+.+\n/from\tstatement\tto\tshortcut\n/g;
			#remove the title, it is being added to the file name and replace with the table field header

			if ($block =~ m/^(Varieties|Subspecies) ([A-Z][a-z]+\s[a-z-]+)/){
				#my $add = $1;
				#my $temp = $desc;
				#$desc = $temp.": ".$add;
				$desc = "Key to all ".$1." of ".$2;
			}
			#add the full description, if present
#NEED FIXED
#id	created_at	updated_at	title	author	description	item	spatial	remarks	source_id	created_by	updated_by	key_file
#this needs to be output to the keys.tsv table
#3854	"2015-04-01 17:04:32"	"2019-11-07 10:52:27"	"Key to Family Groups"		"Key to Family Groups"	Equisetopsida	California			dbaxter@berkeley.edu	niels.klazenga@rbg.vic.gov.au	key-3854-key-to-family-groups.tsv
#3863	"2014-09-23 08:43:46"	"2014-09-23 08:43:46"	"Family Group 8"			"Family Group 8"	California			dbaxter@berkeley.edu	dbaxter@berkeley.edu	key-3863-family-group-8.tsv
			print {$key_fh} $keyCode."\t\"2026-10-01 12:12:12\"\t\"2026-10-10 12:12:12\"\t\"" .$title. "\"\t\"" .$auth. "\"\t\"" .$desc. "\"\t\tCalifornia\t\t\tjason_alexander\@berkeley.edu\tjason_alexander\@berkeley.edu\t".$key_name."\n";

#id	author	year	title	collection_authors	collection_title	edition	series	volume	part	publisher	place_of_publication	pages	url
#4040	"J. Robert Haller, Nancy J. Vivrette, & James R. Griffin "	2012	Abies	"Jepson Flora Project (eds.)"	"Jepson eFlora, http://ucjeps.berkeley.edu/eflora/eflora_display.php?tid=10025, accessed on January 07, 2020"								
			print {$src_fh} $keyCode."\t\"" .$auth. "\"\t".$date."\t\"" .$title. "\"\t\"Jepson Flora Project (eds.)\"\t\"Jepson eFlora\"\t\"" .$rev. "\"\t\t\t\t\t\"University of California, Berkeley\"\t\t".$url."\n";


			close($OUT);
			open($OUT, ">", "$output_dir/$key_name") or die "Could not open $key_name: $!";
		}
	} else {
		print " -> WARNING: ($block) did not match 'Varieties/Subspecies of' pattern.\n";
	}

			# Clean up leading/trailing newlines if necessary
			$block =~ s/^\n+//g; 
			$block =~ s/##########END OF KEY.+\n.+##########END OF KEY//g;

	print $OUT "from\tstatement\tto\tshortcut\n";

	    # Process the block line-by-line so headers/descriptions stay intact 
	    # and only actual data lines get formatted by your subroutine.
	    my @lines = split(/^/m, $block); # Split safely by lines keeping linebreaks
	    for my $line (@lines) {
	        if ($line =~ /^\d+\t/) {
	            $line = format_keybase_line($line);
	        }
	        next if $line =~ m/^[A-Z][a-z]+/;
	        next if $line =~ m/^(TI:|AU:|RV:|DT:)/;
			next if $line =~ m/##########END OF KEY/g; #remove end of key line

	        #next if $line =~ m/^Genera of/;
			next if $line =~ m/^ *$/g; #remove empty lines

			
	        print $OUT $line;
	    }


}

close($IN);
close($OUT);

#Filehandle Fix: Your original code opened my $fh, but read from <IN>. I changed the open to use my $IN and read from my $IN.
#Directory Creation: Added use File::Path qw(make_path); and make_path($output_dir) so Perl automatically creates keybase/upload-2026OCT/ if it doesn't exist, preventing fatal No such file or directory errors when open tries to write to it.
#Undefined Variable: Removed print "$key_name\n"; because $key_name was never defined in your snippet (you likely meant to print $output_name or removed it during debugging).
#Robust Regex: Updated the regex slightly (\b and \s+) to ensure it catches "Family Group [Number]" reliably even if there are slight spacing differences.

print <<EOP;
Keybase Infrataxon files

Keys with genus-species names converted: $found2
Keys with Subtaxa converted: $found3

Keybase "Varieties/Subspecies of" files

TOTAL NEW KEYS found: $found5
TOTAL 2024 KEYS found: $found6

 TOTAL KEYS: $found1

 TOTAL LINES: $found4

EOP

sub format_keybase_line {
    my ($input_line) = @_;

    return $input_line unless $input_line =~ /^\d+\t/;

    chomp($input_line);
    
    $input_line =~ s/([A-Za-z]+) \{([A-Z][A-Za-z]+)/$1\t$2/;
    $input_line =~ s/\}//;
    
    my @fields = split(/\t/, $input_line);

    for my $i (1 .. $#fields) {
        my $val = $fields[$i];
        next unless defined $val;
        
        $val =~ s/^"|"$//g;
        $val =~ s/^\s+|\s+$//g;

        if ($val =~ / /) {
            $val = qq("$val");
        }
        $fields[$i] = $val;
    }

    if (scalar @fields == 3) {
        push(@fields, ""); 
    }

    return join("\t", @fields) . "\n";
}

#Line-by-Line Inside Paragraphs: Instead of sending the whole text block into format_keybase_line (which would instantly bounce it back unmodified because it doesn't start with a number), the script splits each paragraph into individual lines (split(/^/m, $block)).
#Selective Formatting: It checks each line. If it's a data line starting with a number and a tab (1\t...), it runs your formatting rules (adding quotes to fields with spaces, handling brackets, etc.). If it's Family Group 24 or Group 24: Herbs..., it leaves them clean and writes them straight to the .tsv file.
#File Isolation: Each Family Group section safely closes the previous .tsv file and opens a brand new one inside keybase/upload-2026OCT/.
