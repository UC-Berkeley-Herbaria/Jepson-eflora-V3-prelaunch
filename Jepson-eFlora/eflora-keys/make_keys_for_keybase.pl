use strict;
use warnings;
use autodie; # Automatically handles "die if file not found"

my $found1 = 0;
my $found2 = 0;
my $found3 = 0;
my $found4 = 0;
my $UNS_GE = 0;
my $UNS_SP = 0;
my $keyCode = 999999999999;

my $name = 'NULL';
my $auth = 'NULL';
my $rev = 'NULL';
my $date = 'NULL';
my %GET_REVDATE;
my %GET_REV;
my %GET_AUTH;
my %NAME_TO_CODE;

my $uploadDate = "2026OCT";
my ($next_key_number,$genus,$species);
my ($famRevNum,$famDate,$famAuth,$genAuth,$genDate,$genRevNum);
my ($specRevNum,$specDate,$specAuth,$infraRevNum,$infraDate,$infraAuth);


open(IN, "../Synonymy/input/smasch_taxon_ids.txt") || die;
while(<IN>){
	chomp;
	s/X /&times;/;
	
	#s/Encelia farinosa &times;Encelia frutescens/Encelia farinosa &times; Encelia frutescens/;
	s/Encelia farinosa &times;frutescens/Encelia farinosa &times; frutescens/;


# Skip empty lines or lines without a tab
	next unless defined $_ && /\t/;

	my ($smasch_code, $smasch_name) = split(/\t/);

# Make sure both code and name exist before adding to the hash
	if (defined $smasch_name && length($smasch_name) > 0) {
	    # Optional: chomp to remove any trailing newline characters from $smasch_name
	    chomp($smasch_name);
	    $NAME_TO_CODE{$smasch_name} = $smasch_code;
	}

#Why this works:
#next unless defined $_ && /\t/; ensures that blank lines or improperly formatted lines are skipped entirely before split runs.
#The if (defined $smasch_name ...) guard guarantees that $smasch_name has a valid value before Perl tries to use it as a key in %NAME_TO_CODE.
#chomp($smasch_name) strips out any invisible newline characters (\n or \r\n) that often get caught at the end of the second column during a file read.

	
}
close(IN);



#this function indicates the record delimiter. In this case, an empty line
#as such, it needs to be designated after the other files are processed
    local $/="";

#extract authors, dates and revisions from eflora_treatments
open(IN, "../eflora_database/input/plants.txt") || die;
while(<IN>){
     next if m/^#/; #skip lines that are commented out
     next if m/^Admin/;	#skip lines that start with Admin

#++$count_lines;


#The remaining tags have dedicated "&get" subroutines"
	my $taxon_name= &get_taxon_name($_);
	my $TJM2_author=&get_TJM2_author($_);
	my $revision_number=&get_revision_number($_); #revision number is assigned based on which "TJM# AUTHOR" tags are used
	my $revision_date=&get_revision_date($_); #revision date is assigned based on which "TJM# AUTHOR" tags are used, added Mar2017, JAA


##############TAXON NAME 
#the $full_formatted_display_name is the full name including authors and italics tags
#this is required since autonyms have their authority inserted after the species
#and infra taxa lacking a species treatment (ILST) need to have the species author included
#for display purposes (but not searching).

#Some families have alternate names in parens, e.g. "Asteraceae (Compositae)"
#first, make sure the alternate name is capitalized correctly
	if ($taxon_name =~ /^([A-Z]+ACEAE) \(.+\)$/){ 
		$taxon_name = $1; 
	}

	if ($taxon_name =~ /^([A-Z]+ACEAE)$/){ 
		if ($revision_number !~ m/^NULL$/){
			$famRevNum=$revision_number;
		} else {
			$famRevNum="NULL";
		}
		
		if ($revision_date !~ m/^NULL$/){
			$famDate=$revision_date;
		} else {
			$famDate="NULL";
		}
		
		if ($TJM2_author !~ m/^NULL$/){
			$famAuth=$TJM2_author;
			$famAuth =~ s/, except as noted//g;
		} else {
			$famAuth="NULL";
		}

	}
	elsif ($taxon_name =~ /^([A-Z]+)$/){ 
		if ($revision_number !~ m/^NULL$/){
			$genRevNum=$revision_number;
		} else {
			$genRevNum="NULL";
		}
				
		if ($revision_date !~ m/^NULL$/){
			$genDate=$revision_date;
		} else {
			$genDate="NULL";
		}
		
		if ($TJM2_author !~ m/^NULL$/){
			$genAuth=$TJM2_author;
			$genAuth =~ s/, except as noted//g;
		} else {
			$genAuth="NULL";
		}
		
	}
	elsif ($taxon_name =~ /^([A-Z]+ [a-z-]+)$/){ 
		if ($revision_number !~ m/^NULL$/){
			$specRevNum=$revision_number;
		} else {
			$specRevNum="NULL";
		}
		
		if ($revision_date !~ m/^NULL$/){
			$specDate=$revision_date;
		} else {
			$specDate="NULL";
		}
		
		if ($TJM2_author !~ m/^NULL$/){
			$specAuth=$TJM2_author;
			$specAuth =~ s/, except as noted//g;
		} else {
			$specAuth="NULL";
		}

	}
	elsif ($taxon_name =~ /^[A-Z]+ [a-z-]+ (.+) \b(nothosubsp.|subvar.|var\.|subsp\.)/){ 
		if ($revision_number !~ m/^NULL$/){
			$infraRevNum=$revision_number;
		} else {
			$infraRevNum="NULL";
		}
		
		if ($revision_date !~ m/^NULL$/){
			$infraDate=$revision_date;
		} else {
			$infraDate="NULL";
		}
		
		if ($TJM2_author !~ m/^NULL$/){
			$infraAuth=$TJM2_author;
			$infraAuth =~ s/, except as noted//g;
		} else {
			$infraAuth="NULL";
		}

	}
	elsif ($taxon_name =~ /^[A-Z]+ [a-z-]+ \b(nothosubsp.|subvar.|var\.|subsp\.)/){ 
		if ($revision_number !~ m/^NULL$/){
			$infraRevNum=$revision_number;
		} else {
			$infraRevNum="NULL";
		}

		if ($revision_date !~ m/^NULL$/){
			$infraDate=$revision_date;
		} else {
			$infraDate="NULL";
		}

		
		if ($TJM2_author !~ m/^NULL$/){
			$infraAuth=$TJM2_author;
			$infraAuth =~ s/, except as noted//g;
		} else {
			$infraAuth="NULL";
		}

	}

	
#This is tricky because you need to titlecase the genus separately for ILST names
#otherwise the authority gets all lowercased
	if ($taxon_name =~ /^([A-Z]+) ([a-z-]+)$/){ 
	
		$taxon_name=ucfirst(lc($taxon_name));
	
	}
	elsif ($taxon_name =~ /^([A-Z]+) (&times;[a-z-]+)$/){ 
	
		$taxon_name=ucfirst(lc($taxon_name));
	
	}
	elsif ($taxon_name =~ m/ENCELIA farinosa A\. Gray ex Torr\. &times; E\. frutescens/){ #the spontaneous hybrid is kluged because there is only one and it's awkward
		$taxon_name = "Encelia farinosa &times; Encelia frutescens";

		print "HYBRID FOUND: $taxon_name\n\n";
	}
	elsif ($taxon_name =~ /([A-Z]+) ([a-z-]+) (.+) \b(nothosubsp.|subvar.|var\.|subsp\.) ([a-z-]+) .+$/){ #if it is an infra with an author inserted (that's the ".+")
	
		$taxon_name=ucfirst(lc($taxon_name));

	}
	elsif ($taxon_name =~ /([A-Z]+) ([a-z-]+) (.+) \b(nothosubsp.|subvar.|var\.|subsp\.) ([a-z-]+)$/){ #if it is an infra without an author in the name, except if we have forma, those should go through strip name below
		
		$taxon_name=ucfirst(lc($taxon_name));
		$taxon_name=&strip_name($taxon_name); #some have authors before infra rank
	#print "XXXXXXXXXXXXX->$taxon_name\n";
	}
	elsif ($taxon_name =~ /([A-Z]+) ([a-z-]+) \b(nothosubsp.|subvar.|var\.|subsp\.) ([a-z-]+)$/){ #if it is an infra without an author in the name, except if we have forma, those should go through strip name below
		
		$taxon_name=ucfirst(lc($taxon_name));
	
	}
	else { #The rest should be family, genus, or binomial species treatments
	
		if ($taxon_name !~ m/^[A-Z-]+$/){
			if ($taxon_name !~ m/ACEAE/){
				print "PROBLEM NAME FOUND: $taxon_name\n\n";
			}
		}
	
	
		$taxon_name=ucfirst(lc($taxon_name));
		#$taxon_name=&strip_name($taxon_name);
	
	}
	


#then before matching to taxon ids, create a name_for_matching that removes the alternate name
my $name_for_matching = ucfirst(lc($taxon_name));

if ($taxon_name =~ m/Encelia farinosa &times; Encelia frutescens/){ #the spontaneous hybrid is kluged because there is only one and it's awkward
	#$name_for_matching = "Encelia farinosa X Encelia frutescens";
	$name_for_matching = "Encelia farinosa &times; frutescens";
	print "name_for_matching HYBRID FOUND: $name_for_matching\n\n";
}
else{
	foreach ($name_for_matching){
		s/ \(.*\)//;
		s/&times;([A-Z])/&times; $1/;
	}
	#print "name_for_matching FOUND: $name_for_matching\n\n";

}

	my $taxon_id = $NAME_TO_CODE{$name_for_matching};

#PASS DOWN REVISION, DATE AND AUTH
	if ($taxon_name =~ /^[A-Z][a-z]+aceae$/){ 
		if ($famRevNum !~ m/^NULL$/){
			$revision_number = $famRevNum;
		} else {
			$revision_number = "TJM2 Hardcover, 2nd Edition";
		}

		if ($famDate !~ m/^NULL$/){
			$revision_date = $famDate;
		} else {
			$revision_date = "2012";
		}

		if ($famAuth !~ m/^NULL$/){
			$TJM2_author = $famAuth;
		} else {
			$TJM2_author = "Bruce G. Baldwin, Scientific Editor";
		}
	}

	if ($taxon_name =~ /^[A-Z][a-z-]+$/){ 
		if ($genRevNum !~ m/^NULL$/){
			$revision_number = $genRevNum;
		} elsif ($famRevNum !~ m/^NULL$/){
			$revision_number = $famRevNum;
		} else {
			$revision_number = "TJM2 Hardcover, 2nd Edition";
		}

		if ($genDate !~ m/^NULL$/){
			$revision_date = $genDate;
		} elsif ($famDate !~ m/^NULL$/){
			$revision_date = $famDate;
		} else {
			$revision_date = "2012";
		}

		if ($genAuth !~ m/^NULL$/){
			$TJM2_author = $genAuth;
		} elsif ($famAuth !~ m/^NULL$/){
			$TJM2_author = $famAuth;
		} else {
			$TJM2_author = "Bruce G. Baldwin, Scientific Editor";
		}
	}

	if ($taxon_name =~ /^[A-Z][a-z-]+ [a-z-]+$/){ 
		if ($specRevNum !~ m/^NULL$/){
			$revision_number = $specRevNum;
		} elsif ($genRevNum !~ m/^NULL$/){
			$revision_number = $genRevNum;
		} elsif ($famRevNum !~ m/^NULL$/){
			$revision_number = $famRevNum;
		} else {
			$revision_number = "TJM2 Hardcover, 2nd Edition";
		}

		if ($specDate !~ m/^NULL$/){
			$revision_date = $specDate;
		} elsif ($genDate !~ m/^NULL$/){
			$revision_date = $genDate;
		} elsif ($famDate !~ m/^NULL$/){
			$revision_date = $famDate;
		} else {
			$revision_date = "2012";
		}

		if ($specAuth !~ m/^NULL$/){
			$TJM2_author = $specAuth;
		} elsif ($genAuth !~ m/^NULL$/){
			$TJM2_author = $genAuth;
		} elsif ($famAuth !~ m/^NULL$/){
			$TJM2_author = $famAuth;
		} else {
			$TJM2_author = "Bruce G. Baldwin, Scientific Editor";
		}
	}


	if ($taxon_name =~ /([A-Z]+) ([a-z-]+) \b(nothosubsp.|subvar.|var\.|subsp\.) ([a-z-]+)$/){
		if ($infraRevNum !~ m/^NULL$/){
			$revision_number = $infraRevNum;
		}elsif ($specRevNum !~ m/^NULL$/){
			$revision_number = $specRevNum;
		} elsif ($genRevNum !~ m/^NULL$/){
			$revision_number = $genRevNum;
		} elsif ($famRevNum !~ m/^NULL$/){
			$revision_number = $famRevNum;
		} else {
			$revision_number = "TJM2 Hardcover, 2nd Edition";
		}

		if ($infraDate !~ m/^NULL$/){
			$revision_date = $infraDate;
		} elsif ($specDate !~ m/^NULL$/){
			$revision_date = $specDate;
		} elsif ($genDate !~ m/^NULL$/){
			$revision_date = $genDate;
		} elsif ($famDate !~ m/^NULL$/){
			$revision_date = $famDate;
		} else {
			$revision_date = "2012";
		}

		if ($infraAuth !~ m/^NULL$/){
			$TJM2_author = $infraAuth;
		} elsif ($specAuth !~ m/^NULL$/){
			$TJM2_author = $specAuth;
		} elsif ($genAuth !~ m/^NULL$/){
			$TJM2_author = $genAuth;
		} elsif ($famAuth !~ m/^NULL$/){
			$TJM2_author = $famAuth;
		} else {
			$TJM2_author = "Bruce G. Baldwin, Scientific Editor";
		}
	}





# Safely handle undefined $taxon_id first
	if (!defined $taxon_id) {
	    next if defined $name_for_matching && $name_for_matching =~ m/^NULL$/i;
	    print "TAXON_ID (main) non numerical or NULL: " . (defined $name_for_matching ? $name_for_matching : 'undef') . "==>undef\n";
	}
	elsif ($taxon_id !~ m/^\d+$/) {
	    next if $name_for_matching =~ m/^NULL$/i;
	    print "TAXON_ID (main) non numerical or NULL: $name_for_matching==>$taxon_id\n";
	}
	else {
	    # It is defined and matches digits
	    $GET_REVDATE{$taxon_id} = $revision_date;
	    $GET_REV{$taxon_id}     = $revision_number;
	    $GET_AUTH{$taxon_id}    = $TJM2_author;
	}


}
close(IN);

# 1. Open Output Files with Lexical Filehandles
my $FAM_file = 'keybase/keybase_keys_families.txt';
my $GEN_file  = 'keybase/keybase_keys_genera.txt';
my $SPE_file = 'keybase/keybase_keys_species.txt';
my $FGR_file  = 'keybase/keybase_keys_family_groups.txt';
my $GGR_file  = 'keybase/keybase_keys_genus_groups.txt';
my $KGR_file  = 'keybase/keybase_keys_key_to_groups.txt';

my $OUT_file  = 'output/keybase-keys-names-list-'.$uploadDate.'.txt';

open(my $FAM_FH, '>:utf8', $FAM_file) || die;
open(my $GEN_FH,  '>:utf8', $GEN_file) || die;
open(my $SPE_FH, '>:utf8', $SPE_file) || die;
open(my $FGR_FH,  '>:utf8', $FGR_file) || die;
open(my $GGR_FH,  '>:utf8', $GGR_file) || die;
open(my $KGR_FH,  '>:utf8', $KGR_file) || die;

open(my $OUT_FH,  '>:utf8', $OUT_file) || die;

#open ($FAM, ">keybase/keybase_keys_families.txt");
#open ($GEN, ">keybase/keybase_keys_genera.txt");
#open ($SPE, ">keybase/keybase_keys_species.txt");
#open ($FGR, ">keybase/keybase_keys_family_groups.txt");
#open ($GGR, ">keybase/keybase_keys_genus_groups.txt");
#open ($KGR, ">keybase/keybase_keys_key_to_groups.txt");
#open ($UNA, ">keybase/keybase_keys_unabridged.txt");

# 2. Read the Input File
my $treatments = "input/eflora_keys_for_keybase.txt";
my @paragraphs;

{
    # localizing $/ protects the rest of your script from this custom separator
    local $/ = '##########END OF KEY';
    
    open(my $IN_FH, '<:utf8', $treatments);
    @paragraphs = <$IN_FH>;
    # File closes automatically when $IN_FH goes out of scope
}

# 3. Iterate Reverse through the Array
# Using a counter alongside the element for clarity
my $total_elements = $#paragraphs;

#READ THE ARRAY BOTTOM TO TOP
foreach my $i (reverse(0 .. $total_elements)) {
    my $current_key = $paragraphs[$i];
    my $key_index   = $i; # This replaces $key_number=$i

	++$found4;
    # Clean up the trailing separator from each paragraph if needed
    $current_key =~ s/##########END OF KEY$//;

    # ... Proceed with processing $current_key ...

#Salix	9887
#Key to Vegetative Plants
##########END OF KEY
#Salix	9887
#Salix is an anomaly
#three species keys, vegetative, pistillate, and staminate
#no gey to groups
#due to the titles, the species keys are parsing as group keys
#fix these first
#RECOGNIZE KEY TO FAMILY GROUPS PARAGRAPH
    # Check for the Group header in the named variable

#RECOGNIZE FAMILY GROUP KEY PARAGRAPHS
    if ($current_key =~ m/^(Group 1): (Key to Vegetative Plants)\n(Salix)\t([0-9]+)\n/m){
		++$found1;
		$name = $3;
		my $group = $1;
		my $title = $2;
		my $tid = $4;
		
		$date = $GET_REVDATE{$tid};
		$rev = $GET_REV{$tid};
		$auth = $GET_AUTH{$tid};
		
		print "$name $group\n";
		    # Use the named variable instead of $_
			my $modified_key = mod_key($current_key);

			$modified_key =~s/\n+/\n/g; #remove empty lines
			$modified_key =~s/ +\t/\t/g; #remove superfluous tab space
			$modified_key =~s/ +\n/\n/g; #remove superfluous end-of-line space
			print {$GGR_FH} $name." ".$group."\nTI:$title\nAU:$auth\nRV:$rev\nDT:$date\n", $modified_key, "\n##########END OF KEY\n";
		print $OUT_FH $name." ".$group.": ".$title."\n";

	}
    elsif ($current_key =~ m/^(Group 2): (Key to Pistillate Plants)\n(Salix)\t([0-9]+)\n/m){
		++$found1;
		$name = $3;
		my $group = $1;
		my $title = $2;
		my $tid = $4;

		$date = $GET_REVDATE{$tid};
		$rev = $GET_REV{$tid};
		$auth = $GET_AUTH{$tid};

		print "$name $group\n";
		    # Use the named variable instead of $_
			my $modified_key = mod_key($current_key);

			$modified_key =~s/\n+/\n/g; #remove empty lines
			$modified_key =~s/ +\t/\t/g; #remove superfluous tab space
			$modified_key =~s/ +\n/\n/g; #remove superfluous end-of-line space
			print {$GGR_FH} $name." ".$group."\nTI:$title\nAU:$auth\nRV:$rev\nDT:$date\n", $modified_key, "\n##########END OF KEY\n";
		print $OUT_FH $name." ".$group.": ".$title."\n";

	}
	elsif($current_key =~ m/^(Group 3): (Key to Staminate Plants)\n(Salix)\t([0-9]+)\n/m){
		++$found1;
		$name = $3;
		my $group = $1;
		my $title = $2;
		my $tid = $4;

		$date = $GET_REVDATE{$tid};
		$rev = $GET_REV{$tid};
		$auth = $GET_AUTH{$tid};

		print "$name $group\n";
		    # Use the named variable instead of $_


			my $modified_key = mod_key($current_key);

			$modified_key =~s/\n+/\n/g; #remove empty lines
			$modified_key =~s/ +\t/\t/g; #remove superfluous tab space
			$modified_key =~s/ +\n/\n/g; #remove superfluous end-of-line space
			print {$GGR_FH} $name." ".$group."\nTI:$title\nAU:$auth\nRV:$rev\nDT:$date\n", $modified_key, "\n##########END OF KEY\n";
		print $OUT_FH $name." ".$group.": ".$title."\n";

	}
#The following two group keys have been revised
#keybase can only handle 1 key to groups per taxonomic unit
#Key to Groups Based Primarily on Flowering Material
#Key to Groups Based on Fruiting Material
#Keybase is incompatible to having more than one group key 
#independant of the groups.  this has to be combined in the ketbase file to the following:
#Key to Groups
#Brassicaceae	70
#1. Specimens with mostly flowering material
#2. Hairs simple or 0
#3. Cauline leaves 0 or at least some basally lobed to clasping 	Group 1	VERBATIM NAME:Group 1
#3' Cauline leaves always present, not basally lobed or clasping 	Group 2	VERBATIM NAME:Group 2
#2' At least some hairs branched
#4. Ovary, young fruit linear 	Group 3	VERBATIM NAME:Group 3
#4' Ovary, young fruit variously shaped, not linear 	Group 4	VERBATIM NAME:Group 4
#1' Specimens with mostly fruiting material
#5. Fruit silicle
#6. Hairs simple or 0 	Group 5	VERBATIM NAME:Group 5
#6' At least some hairs branched 	Group 6	VERBATIM NAME:Group 6
#5' Fruit silique
#7. At least some hairs branched 	Group 7	VERBATIM NAME:Group 7
#7' Hairs simple or 0 	Group 8	VERBATIM NAME:Group 8
#RECOGNIZE NORMAL KEY TO GROUPS PARAGRAPHS
	elsif($current_key =~ m/^(Key to Groups)\n(Brassicaceae)\t(70)/m){
		++$found1;
		my $group = $1;
		$name = $2;
		my $tid = $3;

		$date = $GET_REVDATE{$tid};
		$rev = $GET_REV{$tid};
		$auth = $GET_AUTH{$tid};

		print $group." of ".$name."\n";
		my $title = "Key to Groups of Brassicaceae";

		    # Use the named variable instead of $_
	#	Group 1	VERBATIM NAME:Group 1
	#Add family names to the Group links as is the proper format for Keybase
	#need to add some of the link so you get a unique phrase to tag the group to the correct family
			$current_key =~ s/\t(Group \d+[A-Z]*)\t(VERBATIM NAME:Group)/\t$name $1\t$2/g;

			my $modified_key = mod_key($current_key);

			$modified_key =~s/\n+/\n/g; #remove empty lines
			$modified_key =~s/ +\t/\t/g; #remove superfluous tab space
			$modified_key =~s/ +\n/\n/g; #remove superfluous end-of-line space
			print {$KGR_FH} "Groups of $name\nTI:$title\nAU:$auth\nRV:$rev\nDT:$date\n", $modified_key, "\n##########END OF KEY\n";
		print $OUT_FH "Groups of ".$name."\n";

	}
#RECOGNIZE FAMILY KEY TO GROUPS PARAGRAPHS
	elsif($current_key =~ m/^(Key to Groups)\n([A-Z][a-z]+aceae)\t(\d+)/m){
		++$found1;
		my $group = $1;
		$name = $2;
		my $tid = $3;
		my $title = $group." of ".$name;

		$date = $GET_REVDATE{$tid};
		$rev = $GET_REV{$tid};
		$auth = $GET_AUTH{$tid};

		print $title."\n";

		    # Use the named variable instead of $_
	#	Group 1	VERBATIM NAME:Group 1
	#Add family names to the Group links as is the proper format for Keybase
	#need to add some of the link so you get a unique phrase to tag the group to the correct family
			$current_key =~ s/\t(Group \d+[A-Z]*)\t(VERBATIM NAME:Group)/\t$name $1\t$2/g;

			my $modified_key = mod_key($current_key);

			$modified_key =~s/\n+/\n/g; #remove empty lines
			$modified_key =~s/ +\t/\t/g; #remove superfluous tab space
			$modified_key =~s/ +\n/\n/g; #remove superfluous end-of-line space
			print {$KGR_FH} "Groups of $name\nTI:$title\nAU:$auth\nRV:$rev\nDT:$date\n", $modified_key, "\n##########END OF KEY\n";
		print $OUT_FH $title."\n";
	}
#see below for reason why this is added
#family have to be loaded before genera
#add another one in case someone adds a title to the key to groups for a family
#RECOGNIZE FAMILY KEY TO GROUPS PARAGRAPHS with title
	elsif($current_key =~ m/^(Key to Groups):\s+(.+)\n([A-Z][a-z]+aceae)\t(\d+)/m){
		++$found1;
		my $group = $1;
		$name = $3;
		my $tid = $4;
		my $title = $group." of ".$name.": ".$2;

		$date = $GET_REVDATE{$tid};
		$rev = $GET_REV{$tid};
		$auth = $GET_AUTH{$tid};

		print $title."\n";

		    # Use the named variable instead of $_
	#	Group 1	VERBATIM NAME:Group 1
	#Add family names to the Group links as is the proper format for Keybase
	#need to add some of the link so you get a unique phrase to tag the group to the correct family
			$current_key =~ s/\t(Group \d+[A-Z]*)\t(VERBATIM NAME:Group)/\t$name $1\t$2/g;

			my $modified_key = mod_key($current_key);

			$modified_key =~s/\n+/\n/g; #remove empty lines
			$modified_key =~s/ +\t/\t/g; #remove superfluous tab space
			$modified_key =~s/ +\n/\n/g; #remove superfluous end-of-line space
			print {$KGR_FH} "Groups of $name\nTI:$title\nAU:$auth\nRV:$rev\nDT:$date\n", $modified_key, "\n##########END OF KEY\n";
		print $OUT_FH $title."\n";
	}
#Malcothamnus
#Key to Groups: Estimated measurements for fresh, rather than dry, material included in curly brackets {} and underlined. Key based on flowering and fruiting specimens with stem hairs measured from first internode below inflorescence. Known introductions of taxa outside natural ranges are considered in key; consult maps of geographic ranges of taxa when making identifications. If specimen is from a transition zone between taxa, it may be morphologically intermediate and not key well; notes helpful in identifying some intermediates available in descriptions of parent taxa.
#this key is unique as it has a title after the key to groups tag
#this is a genus, so i gets in key to groups file
#RECOGNIZE FAMILY KEY TO GROUPS PARAGRAPHS with title
	elsif($current_key =~ m/^(Key to Groups):\s+(.+)\n([A-Z][a-z]+)\t(\d+)/m){
		++$found1;
		my $group = $1;
		$name = $3;
		my $tid = $4;
		my $title = $group." of ".$name.": ".$2;

		$date = $GET_REVDATE{$tid};
		$rev = $GET_REV{$tid};
		$auth = $GET_AUTH{$tid};

		print $title."\n";

		    # Use the named variable instead of $_
	#	Group 1	VERBATIM NAME:Group 1
	#Add family names to the Group links as is the proper format for Keybase
	#need to add some of the link so you get a unique phrase to tag the group to the correct family
			$current_key =~ s/\t(Group \d+[A-Z]*)\t(VERBATIM NAME:Group)/\t$name $1\t$2/g;

			my $modified_key = mod_key($current_key);

			$modified_key =~s/\n+/\n/g; #remove empty lines
			$modified_key =~s/ +\t/\t/g; #remove superfluous tab space
			$modified_key =~s/ +\n/\n/g; #remove superfluous end-of-line space
			print {$KGR_FH} "Groups of $name\nTI:$title\nAU:$auth\nRV:$rev\nDT:$date\n", $modified_key, "\n##########END OF KEY\n";
		print $OUT_FH $title."\n";
	}
#RECOGNIZE GENUS KEY TO GROUPS PARAGRAPHS
	elsif($current_key =~ m/^(Key to Groups)\n([A-Z][a-z-]+)\t(\d+)/m){
		++$found1;
		my $group = $1;
		$name = $2;
		my $tid = $3;
		my $title = $group." of ".$name;

		$date = $GET_REVDATE{$tid};
		$rev = $GET_REV{$tid};
		$auth = $GET_AUTH{$tid};

		print $title."\n";

		    # Use the named variable instead of $_
	#	Group 1	VERBATIM NAME:Group 1
	#Add family names to the Group links as is the proper format for Keybase
	#need to add some of the link so you get a unique phrase to tag the group to the correct family
			$current_key =~ s/\t(Group \d+[A-Z]*)\t(VERBATIM NAME:Group)/\t$name $1\t$2/g;

			my $modified_key = mod_key($current_key);

			$modified_key =~s/\n+/\n/g; #remove empty lines
			$modified_key =~s/ +\t/\t/g; #remove superfluous tab space
			$modified_key =~s/ +\n/\n/g; #remove superfluous end-of-line space
			print {$KGR_FH} "Groups of $name\nTI:$title\nAU:$auth\nRV:$rev\nDT:$date\n", $modified_key, "\n##########END OF KEY\n";
		print $OUT_FH $title."\n";
	}
#RECOGNIZE FAMILY GROUP KEY PARAGRAPHS
#Group 1: Hairs simple or 0; cauline leaves 0 or at least some basally lobed to clasping
	elsif($current_key =~ m/^(Group \d+):\s+(.+)\n([A-Z][a-z-]+aceae)\t([0-9]+)\n/m){
		++$found1;
		my $group = $1;
		$name = $3;
		my $tid = $4;
		my $title = "Key to ".$name." ".$group.": ".$2;

		$date = $GET_REVDATE{$tid};
		$rev = $GET_REV{$tid};
		$auth = $GET_AUTH{$tid};

		print $name." ".$group."\n";

		    # Use the named variable instead of $_

			my $modified_key = mod_key($current_key);

			$modified_key =~s/\n+/\n/g; #remove empty lines
			$modified_key =~s/ +\t/\t/g; #remove superfluous tab space
			$modified_key =~s/ +\n/\n/g; #remove superfluous end-of-line space
			print {$FGR_FH} "Groups of $name\nTI:$title\nAU:$auth\nRV:$rev\nDT:$date\n", $modified_key, "\n##########END OF KEY\n";
		print $OUT_FH $title."\n";
	}
#RECOGNIZE GENUS GROUP KEY PARAGRAPHS
	elsif($current_key =~ m/^(Group \d+):\s+(.+)\n([A-Z][a-z-]+)\t([0-9]+)\n/m){
		++$found1;
		my $group = $1;
		$name = $3;
		my $tid = $4;
		my $title = "Key to ".$name." ".$group.": ".$2;

		$date = $GET_REVDATE{$tid};
		$rev = $GET_REV{$tid};
		$auth = $GET_AUTH{$tid};

		print $name." ".$group."\n";

		    # Use the named variable instead of $_

			my $modified_key = mod_key($current_key);

			$modified_key =~s/\n+/\n/g; #remove empty lines
			$modified_key =~s/ +\t/\t/g; #remove superfluous tab space
			$modified_key =~s/ +\n/\n/g; #remove superfluous end-of-line space
			print {$GGR_FH} $name." ".$group."\nTI:$title\nAU:$auth\nRV:$rev\nDT:$date\n", $modified_key, "\n##########END OF KEY\n";
		print $OUT_FH $name." ".$group.": ".$title."\n";

	}
#RECOGNIZE CAREX GROUP 11 KEY PARAGRAPHS
	elsif($current_key =~ m/^(Group 11[A-Z]):\s+(.+)\n(Carex)\t([0-9]+)\n/m){
		++$found1;
		my $group = $1;
		$name = $3;
		my $tid = $4;
		my $title = "Key to ".$name." ".$group.": ".$2;

		$date = $GET_REVDATE{$tid};
		$rev = $GET_REV{$tid};
		$auth = $GET_AUTH{$tid};

		print $name." ".$group."\n";

		    # Use the named variable instead of $_
	#	Group 1	VERBATIM NAME:Group 1
	#Add family names to the Group links as is the proper format for Keybase
	#need to add some of the link so you get a unique phrase to tag the group to the correct family
			$current_key =~ s/\t(Group \d+[A-Z]*)\t(VERBATIM NAME:Group)/\t$name $1\t$2/g;

			my $modified_key = mod_key($current_key);


			$modified_key =~s/\n+/\n/g; #remove empty lines
			$modified_key =~s/ +\t/\t/g; #remove superfluous tab space
			$modified_key =~s/ +\n/\n/g; #remove superfluous end-of-line space
			print {$GGR_FH} $name." ".$group."\nTI:$title\nAU:$auth\nRV:$rev\nDT:$date\n", $modified_key, "\n##########END OF KEY\n";
		print $OUT_FH $name." ".$group.": ".$title."\n";

	}
#RECOGNIZE FAMILY PARAGRAPHS
	elsif($current_key =~ m/^([A-Z][a-z]+aceae)\t([0-9]+)\n/m){
		++$found1;
		my $family = $1;
		my $title = "Key to the Genera of ".$family;
		my $tid = $2;
		
		$date = $GET_REVDATE{$tid};
		$rev = $GET_REV{$tid};
		$auth = $GET_AUTH{$tid};

		print "Genera of ".$family."\n";
		    # Use the named variable instead of $_
			my $modified_key = mod_key($current_key);

			$modified_key =~s/\n+/\n/g; #remove empty lines
			$modified_key =~s/ +\t/\t/g; #remove superfluous tab space
			$modified_key =~s/ +\n/\n/g; #remove superfluous end-of-line space
			print {$FAM_FH} "Genera of ".$family."\nTI:$title\nAU:$auth\nRV:$rev\nDT:$date\n", $modified_key, "\n##########END OF KEY\n";
		print $OUT_FH "Genera of ".$family."\n";

	}
#RECOGNIZE GENUS PARAGRAPHS
	elsif($current_key =~ m/^([A-Z][a-z-]+)\t([0-9]+)\n/m){
		++$found1;
		$name = $1;
		my $title = "Key to the Species of ".$name;
		my $tid = $2;
		
		$date = $GET_REVDATE{$tid};
		$rev = $GET_REV{$tid};
		$auth = $GET_AUTH{$tid};

		print "Species of ".$name."\n";
		    # Use the named variable instead of $_
			my $modified_key = mod_key($current_key);

			$modified_key =~s/\n+/\n/g; #remove empty lines
			$modified_key =~s/ +\t/\t/g; #remove superfluous tab space
			$modified_key =~s/ +\n/\n/g; #remove superfluous end-of-line space
			print {$GEN_FH} "Species of ".$name."\nTI:$title\nAU:$auth\nRV:$rev\nDT:$date\n", $modified_key, "\n##########END OF KEY\n";
		print $OUT_FH "Species of ".$name."\n";

	}
#RECOGNIZE SPECIES PARAGRAPHS
	elsif($current_key =~ m/^([A-Z][a-z-]+ [a-z-]+)\t([0-9]+)\n/m){
		++$found1;
		$name = $1;

		my $tid=$2;

		$date = $GET_REVDATE{$tid};
		$rev = $GET_REV{$tid};
		$auth = $GET_AUTH{$tid};

		    # Use the named variable instead of $_
			my $modified_key = mod_key($current_key);

			$modified_key =~s/\n+/\n/g; #remove empty lines
			$modified_key =~s/ +\t/\t/g; #remove superfluous tab space
			$modified_key =~s/ +\n/\n/g; #remove superfluous end-of-line space
			if ($modified_key =~ m/ var. [a-z-]+/){
				print $OUT_FH "Varieties of ".$name."\n";
				print "Varieties of ".$name."\n";
				my $title = "Key to the Varieties of ".$name;
				print {$SPE_FH} "Varieties of ".$name."\nTI:$title\nAU:$auth\nRV:$rev\nDT:$date\n", $modified_key, "\n##########END OF KEY\n";

			}
			elsif ($modified_key =~ m/ subsp. [a-z-]+/){
				print $OUT_FH "Subspecies of ".$name."\n";
				print "Subspecies of ".$name."\n";
				my $title = "Key to the Subspecies of ".$name;
				print {$SPE_FH} "Subspecies of ".$name."\nTI:$title\nAU:$auth\nRV:$rev\nDT:$date\n", $modified_key, "\n##########END OF KEY\n";

			} else {
				print $OUT_FH "BABDBADBABD-->".$name."\n";
				print "BABDBADBABD-->$name\n";
				my $title = "Key to the BABDBADBABD";

			}

			
	} else {
		
		if ($current_key !~ m/^ *$/){
			++$found3;
			print "BAD KEYS-->".$current_key."\n\n";
		}
	}

}


close ($FAM_FH);
close ($GEN_FH);
close ($SPE_FH);

close ($FGR_FH);
close ($GGR_FH);
close ($KGR_FH);

print <<EOP;
Keybase Family Group files
Keys Unconverted: $found3

TOTAL KEYS: $found1

TOTAL LINES: $found4

EOP

#Lexical Filehandle (my $fh): The old IN is a global symbol. If another part of your script uses IN, they will conflict. $fh is scoped only to this block.
#Three-Argument Open: open($fh, '<:utf8', $path) is much safer. It prevents accidental file overwriting if the filename starts with >.
#Encoding (:utf8): Botanical data often contains special characters (like × for hybrids). Specifying the encoding prevents character corruption.
#Removed the split bug: In your original code, split(/$_/) was essentially trying to split a string using itself as the delimiter, which usually results in an empty list. I replaced it with the actual line content ($line or $_).
#Whitespace Protection: Added a check (next unless /\S/) and a trim. Text files often have trailing spaces or empty lines at the end that can create "ghost" entries in your %FOUND hash.
#autodie: Using use autodie; at the top of your script means you don't have to write || die "..." after every open or close statement.


#Localizing the Record Separator (local $/): By putting the file reading inside a block { ... } and using local, you change the separator only for that specific file read. As soon as the block ends, Perl restores $/ to the standard newline \n.
#Lexical Filehandles (my $FKGR_FH): The old style (FKGR) creates global symbols. Lexical filehandles are much safer and automatically close when the variable goes out of scope, preventing memory leaks.
#UTF-8 Encoding: Adding :utf8 to the open statement is essential for taxonomic data, as it ensures characters like the hybrid symbol (×) or accented names (e.g., Née) are read and written correctly.
#Explicit Loop Variable: Using foreach my $i (...) and assigning $paragraphs[$i] to a named variable like $current_key is much easier to read and debug than relying on the default variable $_.
#Separator Removal: When you change $/, the separator is included at the end of every element in the array. I added a line ($current_key =~ s/separator$//;) to strip that off so you have clean data to work with inside the loop.


sub mod_key {
    my $key = shift;
    my @key_lines = split(/\n/, $key);
    my @processed_lines;

    # Check if the key only consists of a single couplet (1. and 1')
    my $max_couplet_num = 0;
    foreach my $l (@key_lines) {
        if ($l =~ /^\s*(\d+)(\.|&prime;)/) {
            $max_couplet_num = $1 if $1 > $max_couplet_num;
        }
    }
    my $is_single_couplet_key = ($max_couplet_num == 1);

    for (my $j = 0; $j <= $#key_lines; $j++) {
        my $line = $key_lines[$j];
        next if $line =~ /^ *$/; # Skip empty lines

        # If the line does NOT start with a number and a dot/prime, it's a title, 
        # header (like "Key to Groups" or "Carex Group 1"), or metadata. Print as-is.
        if ($line !~ /^\s*(\d+)(\.|&prime;)/) {
            push @processed_lines, $line;
            next;
        }

        # If it ends with a Group designation (e.g., "Group 1"), keep it completely as-is.
        if ($line =~ /\tGroup\s+\d+\b/ || $line =~ /\bGroup\s+\d+\b\s*$/) {
            push @processed_lines, $line;
            next;
        }

        my $is_sub_branch = 0;
        my $next_num = '';

        # Only evaluate sub-branches if this is NOT a single-couplet key
        if (!$is_single_couplet_key) {
            if ($j + 1 <= $#key_lines && $key_lines[$j + 1] =~ /^\s*(\d+)(\.|&prime;)/) {
                $next_num = $1;
                if ($j + 2 <= $#key_lines && $key_lines[$j + 1] =~ /(subsp\.|var\.)/ && $key_lines[$j + 2] =~ /(subsp\.|var\.)/) {
                    $is_sub_branch = 1;
                }
            }
        }

        # Case 1: It's an intermediate lead-in to a sub-branch (multi-couplet keys only)
        if ($is_sub_branch) {
            if ($line =~ /^(\d+)(\.|&prime;)\s(.*?)(?:\t.*)?$/) {
                my $num = $1;
                my $prime = $2;
                my $content = $3;
                push @processed_lines, "$num\t$content\t$next_num";
            }
        }
        # Case 2: Line has a VERBATIM NAME (Standard terminal taxon processing)
        elsif ($line =~ m/\t(.+)\tVERBATIM NAME:(.+)/) {
            my $text = $1;
            my $verbatim = $2;
            
            if ($line =~ /^(\d+)(\.|&prime;)\s(.+?)\t/) {
                my $num = $1;
                my $prime = $2;
                my $content = $3;
                push @processed_lines, "$num\t$content\t$text";
            }
        }
        # Case 3: Standard intermediate couplet pointing to a next number
        elsif (!$is_single_couplet_key && $j + 1 <= $#key_lines && $key_lines[$j + 1] =~ /^\s*(\d+)(\.|&prime;)/) {
            my $n_num = $1;
            if ($line =~ /^(\d+)(\.|&prime;)\s(.+)/) {
                my $num = $1;
                my $prime = $2;
                my $content = $3;
                push @processed_lines, "$num\t$content\t$n_num";
            }
        }
        # Case 4: Single-couplet fallback or Error Handling
        else {
            if ($is_single_couplet_key) {
                if ($line =~ /^(\d+)(\.|&prime;)\s(.+)$/) {
                    my $num = $1;
                    my $prime = $2;
                    my $content = $3;
                    # If it has a verbatim name block trailing it, clean it up as a terminal line
                    if ($content =~ s/\t(.+)\tVERBATIM NAME:.+$//) {
                    	my $text = $1;
                        push @processed_lines, "$num\t$content\t$text";
                    } else {
                        push @processed_lines, "$num\t$content\tBADNAME ERROR";
                    }
                }
            } else {
                warn "INVESTIGATE POSSIBLE ERROR (Inconsistent infraspecific split) around line: $line\n";
                push @processed_lines, "ERROR_LINE\t$line";
            }
        }
    }

    # Custom sort that keeps non-numeric header/title lines at the top, 
    # followed by numeric couplets sorted numerically.

   # Custom sort with safely scoped variables to avoid uninitialized value warnings
    return join("\n", sort { 
        my $is_num_a = ($a =~ /^\s*(\d+)\t/);
        my $is_num_b = ($b =~ /^\s*(\d+)\t/);

        if (!$is_num_a && !$is_num_b) { return 0; } 
        if (!$is_num_a) { return -1; }             # Headers/Titles stay at the top
        if (!$is_num_b) { return 1; }

        my ($num_a) = $a =~ /^\s*(\d+)/;
        my ($num_b) = $b =~ /^\s*(\d+)/;
        
        # Fallback to 0 if undef to completely silence warnings
        $num_a ||= 0;
        $num_b ||= 0;
        
        return $num_a <=> $num_b;
    } @processed_lines);




#return join("\n", sort { 
#        ($num_a) = $a =~ /^(\d+)/;
#        ($num_b) = $b =~ /^(\d+)/;
#        $num_a <=> $num_b;
#    } @processed_lines);

}




#original
#sub mod_key {
#	my $key =shift;
#	my @key_lines =split(/\n/,$key);
#	foreach my $j (0 .. $#key_lines){

		
#RECOGNIZE LINES WITH TARGETS
#		if($key_lines[$j] =~m/\t(.+)\tVERBATIM NAME:.+/){
#			my $target=$1;
#			$key_lines[$j] =~s/\tVERBATIM NAME:.+$//mg;
#			$key_lines[$j] =~s/^(\d+)(\.|&prime;)\s(.+)/$1$2\t$3/mg;
#			$key_lines[$j] =~s/^(\d+)&prime;/$1'/mg;
#		}
#		else{
#ASSUME THAT THE LINE FOLLOWING A LINE WITHOUT A TARGET IS THE SUCCESSOR, #USE ITS NUMBER AS THE TARGET
#			($next_key_number=$key_lines[$j+1]) =~s/^(\d+)(\.|&prime;)\s.+/$1/mg;
#			$key_lines[$j] =~s/^(\d+\.)\s(.+)/$1\t$2\t$next_key_number/mg;
#			$key_lines[$j] =~s/^(\d+)&prime;\s(.+)/$1'\t$2\t$next_key_number/mg;
#		}
#	}


#return join("\n",sort {$a <=> $b}(@key_lines));
#}

#In your original mod_key subroutine, if a line has a VERBATIM NAME: target, it strips it and formats the line number/text. If it doesn't have a target, it automatically grabs the line number from the next immediate line ($key_lines[$j+1]) and assigns #it as the target.

#However, when a couplet leads to a sub-breakdown (like couplet 7 leading to couplets 8 and 8'), the text of line 7 doesn't contain a terminal taxon name or a VERBATIM NAME: tag; it just ends with text like ...width of berry. Because your current code #falls into the else block, it looks at the very next line (8. Persistent calyx ring...), extracts its number (8), and correctly appends it as the target for line 7.

#The trouble comes in when dealing with lines that do contain taxon names (like Vaccinium shastense VERBATIM NAME:...) or when inconsistencies occur.

#Updated mod_key Subroutine
#Here is the modified version of your mod_key subroutine that correctly handles intermediate branching couplets (like 7 pointing to 8) while parsing out terminal names and flagging potential errors where a sub-taxa split is inconsistent or malformed.

#What this changes:
#Intermediate Pointers (Couplet 7 $\to$ 8): By checking if the subsequent line begins with a digit ($key_lines[$j + 1] =~ /^(\d+)(\.|&prime;)/), the script correctly identifies that this line is branching into a sub-couplet rather than a species. It #extracts that number (8) and appends it to line 7 as required by Keybase, avoiding any blank or misplaced species names.
#Error Logging for Inconsistencies: If a choice leads into a dead end or an unexpected structure where one branch splits into a sub-species/variety and the parallel branch does not (or formatting is broken), it triggers the else block, prints a warning (INVESTIGATE POSSIBLE ERROR), and marks it so you can review those specific treatment anomalies manually.

sub get_taxon_name {
    my $par = shift; #each paragraph is separated by a blank line
    my @lines=split(/\n/,$par); #the array of lines within a paragraph are values separated by a new line
	if($lines[0]=~/^(POSSIBLY IN CA|EXTIRPATED ALIEN|EXTIRPATED WAIF|EXTIRPATED WEED|HISTORICAL WAIF|SPONTANEOUS HYBRID|GARDEN AND URBAN WEED|AGRICULTURAL, GARDEN, OR URBAN WEED|URBAN WEED EXPECTED IN WILDLANDS)/){
        return $lines[1]; #the name is what's on the second line
	}
    elsif($lines[0]=~/^(AGRICULTURAL WEED|GARDEN WEED|URBAN WEED|WAIF|EXTIRPATED)/){
        return $lines[1]; #the name is what's on the second line
	}
    elsif( $lines[0]=~/^(EXTIRPATED NATIVE|NATIVE|NATURALIZED)/){ #if the first line starts with...
        return $lines[1]; #the name is the contents of the second line
        #The name for Zeltnera arizonica is on line 2, Line 0 is NATIVE and line 1 is EXTIRPATED
        #in the old code, this was first as 'if', but Zeltnera arizonica was always and error, 
        #since line 1 is not the name, making this EXTIRPATED NATIVE fixes this issue
    }
    elsif( $lines[0]=~/^(CAPTION|LYCOPHYTES|FERNS|gymnosperms|nymphaeales|magnoliids|ceratophyllales|eudicots)/i){ #skip the caption lines
        return "NULL"; #don't return anything for that paragraph
    }
    elsif( $lines[0]=~/^[A-Z][A-Z][A-Z]/){ #elsif the first line starts with three capital letters...
        return $lines[0]; #the name is what's on the first line
    }
    else{ #otherwise...
        return "NULL"; #don't return anything for that paragraph
    }
}

sub get_TJM2_author {
		my $par = shift;
		if($par =~ /TJM15X AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		elsif($par =~ /TJM14X AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		elsif($par =~ /TJM13X AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		elsif($par =~ /TJM12X AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		elsif($par =~ /TJM11X AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		elsif($par =~ /TJM10X AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		elsif($par =~ /TJM9X AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		elsif($par =~ /TJM8X AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		elsif($par =~ /TJM7X AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		elsif($par =~ /TJM6X AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		elsif($par =~ /TJM5X AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		elsif($par =~ /TJM4X AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		elsif($par =~ /TJMXXX AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		elsif($par =~ /TJMXX AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		elsif($par =~ /TJMX AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		elsif($par =~/TJM2 AUTHOR: *(.+)/){
			return "'".$1."'"; 
		}
		else{
			#return "Bruce G. Baldwin, Scientific Editor";
			return "NULL";
		}
}


sub get_revision_number {
	my $par = shift;
	if ($par =~ m/TJM15X AUTHOR:/){
		return "'Revision 15'";
	}
	elsif ($par =~ m/TJM14X AUTHOR:/){
		return "'Revision 14'";
	}
	elsif ($par =~ m/TJM13X AUTHOR:/){
		return "'Revision 13'";
	}
	elsif ($par =~ m/TJM12X AUTHOR:/){
		return "'Revision 12'";
	}
	elsif ($par =~ m/TJM11X AUTHOR:/){
		return "'Revision 11'";
	}
	elsif ($par =~ m/TJM10X AUTHOR:/){
		return "'Revision 10'";
	}
	elsif ($par =~ m/TJM9X AUTHOR:/){
		return "'Revision 9'";
	}
	elsif ($par =~ m/TJM8X AUTHOR:/){
		return "'Revision 8'";
	}
	elsif ($par =~ m/TJM7X AUTHOR:/){
		return "'Revision 7'";
	}
	elsif ($par =~ m/TJM6X AUTHOR:/){
		return "'Revision 6'";
	}
	elsif ($par =~ m/TJM5X AUTHOR:/){
		return "'Revision 5'";
	}
	elsif ($par =~ m/TJM4X AUTHOR:/){
		return "'Revision 4'";
	}
	elsif ($par =~ m/TJMXXX AUTHOR:/){
		return "'Revision 3'";
	}
	elsif ($par =~ m/TJMXX AUTHOR:/){
		return "'Revision 2'";
	}
	elsif ($par =~ m/TJMX AUTHOR:/){
		return "'Revision 1'";
	}
	else {
		#return "TJM2 Hardcover, 2nd Edition";
		return "NULL";
	}
}

sub get_revision_date {
	my $par = shift;
	if ($par =~ m/TJM15X AUTHOR: .*/){
		return "2027";
	}
	elsif ($par =~ m/TJM14X AUTHOR: .*/){
		return "2026";
	}
	elsif ($par =~ m/TJM13X AUTHOR: .*/){
		return "2025";
	}
	elsif ($par =~ m/TJM12X AUTHOR: .*/){
		return "2023";
	}
	elsif ($par =~ m/TJM11X AUTHOR: .*/){
		return "2022";
	}
	elsif ($par =~ m/TJM10X AUTHOR: .*/){
		return "2022";
	}
	elsif ($par =~ m/TJM9X AUTHOR: .*/){
		return "2021";
	}
	elsif ($par =~ m/TJM8X AUTHOR: .*/){
		return "2020";
	}
	elsif ($par =~ m/TJM7X AUTHOR: .*/){
		return "2019";
	}
	elsif ($par =~ m/TJM6X AUTHOR: .*/){
		return "2018";
	}
	elsif ($par =~ m/TJM5X AUTHOR: .*/){
		return "2017";
	}
	elsif ($par =~ m/TJM4X AUTHOR: .*/){
		return "2016";
	}
	elsif ($par =~ m/TJMXXX AUTHOR: .*/){
		return "2015";
	}
	elsif ($par =~ m/TJMXX AUTHOR: .*/){
		return "2014";
	}
	elsif ($par =~ m/TJMX AUTHOR: .*/){
		return "2013";
	}
	elsif ($par =~ m/TJM2 AUTHOR: .*/){
		return "2012";
	}
	else {
		return "NULL";
	}
}

sub strip_name{
local($_) = @_;

s/"//g;
$_=ucfirst($_);

s/  +/ /g;
s/^ +//;
s/ +$//;

#encelioides (Cav.) Benth. & Hook. f. ex A. Gray subsp. exauriculata
s/Hook\. f\. ex A\. Gray/Hook. filius ex A. Gray/i;

#add additional 'filial' authorities at this point so they parse correctly, JAA
s/Ait\. f\./Ait. filius/g;
s/Backh\. f\./Backh. filius/g;
s/Baker f\./Baker filius/g;
s/Bakh\. f\./Bakh. filius/g;
s/Balf\. f\./Balf. filius/g;
s/Burm\. f\./Burm. filius/g;
s/Brunner,? f\./Brunner filius/g;
s/Celakovsky f\./L.F. Celak./g;
s/Delar\. f\./Delar. filius/g;
s/Forst\. f\./Forst. filius/g;
s/Gaertn\. f\./Gaertn. filius/g;
s/Gagnaire f\./Gagnaire filius/g;
s/Haage f\./Haage filius/g;
s/Haller f\./Haller filius/g;
s/Hallier f\./Hallier filius/g;
s/Harr\. f\./Harr. filius/g;
s/Hedw\. f\./Hedw. filius/g;
s/Hirats\. f\./Hirats. filius/g;
s/Hook\. f\./Hook. filius/g;
s/Hooker f\./Hooker filius/g; #some people dont abbreviate Hooker
s/Jacq\. f\./Jacq. filius/g;
s/Kickx f\./Kickx filius/g;
s/Kampm\. f\./Kampm. filius/g;
s/Keng f\./Keng filius/g;
s/Klokov f\./Klokov filius/g;
#s/L\. f\. sulcat/f. sulcat/g;

s/L\. f\. var./L. filius var./g;
s/L\. f\. subsp./L. filius subsp./g;
s/L\. f\./L. filius/g;
s/L\. *filius azure/L. f. azure/g; #fix special cases where L. f. is a forma name not filius, Anagallis arvensis L. f. azurea Hyl.
s/L\. *filius vine/L. f. vine/g; #fix special cases where L. f. is a forma name not filius, Allium vineale L. f. vineale
s/L\. *filius comp/L. f. comp/g; #fix special cases where L. f. is a forma name not filius, Allium vineale L. f. compactum L.
s/L\. *filius tome/L. f. tome/g; #fix special cases where L. f. is a forma name not filius, Acer rubrum L. f. tomemtosum L. 
s/L\. *filius sang/L. f. sang/g; #fix special cases where L. f. is a forma name not filius, Acer negundo L. f. sanguineum L. Martin
s/L\. *filius masc/L. f. masc/g; #fix special cases where L. f. is a forma name not filius, Orchis morio L. f. mascula L.
s/L\. *filius lute/L. f. lute/g; #fix special cases where L. f. is a forma name not filius, Ophrys insectifera L. f. luteomarginata L. Lewis
s/L\. *filius micr/L. f. micr/g; #fix special cases where L. f. is a forma name not filius, Jasminum humile L. f. microphyllum L.C. Chia
s/L\. *filius sask/L. f. sask/g; #fix special cases where L. f. is a forma name not filius, Carex capillaris L. f. saskatschewana (Boeckeler) L.H. Bailey
s/L\. *filius negl/L. f. negl/g; #fix special cases where L. f. is a forma name not filius, Celtis occidentalis L. f. neglecta L.
s/L\. *filius duri/L. f. duri/g; #fix special cases where L. f. is a forma name not filius, Eryngium campestre L. f. duriberum L.
s/L\. *filius glab/L. f. glab/g; #fix special cases where L. f. is a forma name not filius, Dioscorea villosa L. f. glabrata L.
s/L\. *filius prae/L. f. prae/g; #fix special cases where L. f. is a forma name not filius, Silphium trifoliatum L. f. praecisum L.M. Perry
s/L\. *filius pinn/L. f. pinn/g; #fix special cases where L. f. is a forma name not filius, Quercus alba L. f. pinntifida L.
s/L\. *filius sulc/L. f. sulc/g; #fix special cases where L. f. is a forma name not filius, Zostera marina L. f. sulcatifolia Setchell
s/L\. *filius pinn/L. f. vill/g; #fix special cases where L. f. is a forma name not filius, Cardiospermum corindum L. f. villosum (Mill.) Radlk
s/Lestib\. f\./Lestib. filius/g;
s/Lindb\. f\./Lindb. filius/g;
s/Lindm\. f\./Lindm. filius/g;
s/Luer f\./Luer filius/g;
s/Michx\. f\./F. Michx./g;
s/Michaux f\./F. Michx./g;
s/Occhioni f\./Occhioni filius/g;
s/Pearsall f\./Pearsall filius/g;
s/Phil\. f\./Phil. filius/g;
s/Rchb\. f\./Rchb. filius/g;
s/Rech\. f\./Rech. filius/g;
s/Rehb\. f\./Rehb. filius/g;
s/Reichenb\. f\./Reichenb. filius/g;
s/Reichenbach f\./Reichenbach filius/g;
s/Scheuchzer f\./Scheuchzer filius/g;
s/Schultes f\./Schultes filius/g;
s/Schult\. f\./Schult. filius/g;
s/Wallr\. f\./Wallr. filius/g;
s/Wendl\. f\./Wendl. filius/g;



s/,//g; #delete stray commas

s/^([A-Z][A-Za-z-]+) ([-a-z]+) ?.* (subvar\.|subsp\.|var\.|f\.|nothosubsp\.) ([-a-z]+).*/$1 $2 $3 $4/ ||
s/^([A-Z][A-Za-z-]+) (&times;)([-a-z]+) .+/$1 $2$3/||
s/^([A-Z][A-Za-z-]+) (&times;)([-a-z]+)/$1 $2$3/||
s/^([A-Z][A-Za-z-]+) ([-a-z]+) .+/$1 $2/||
s/^([A-Z][A-Za-z-]+) ([-a-z]+)/$1 $2/||
s/^(&times;)([A-Z][a-z-]+) ([-a-z]+) (.+)/$1$2 $3/||
s/^(&times;)([A-Z][a-z-]+) ([-a-z]+)/$1$2 $3/;
s/  +/ /;
s/^ +//;
s/ +$//;


#print "$_ \n";
$_;
}

