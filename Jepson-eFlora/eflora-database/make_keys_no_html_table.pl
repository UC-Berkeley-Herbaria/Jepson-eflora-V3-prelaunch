use strict;
use warnings;
use POSIX qw(strftime);


# Configuration
my $input_file  = '../eflora_keys/input/eflora_keys_no_html.txt';          # Replace with your actual text file name
my $output_file = 'output/load_eflora_keys_no_html.sql';
my $table_name  = 'eflora_keys_no_html';

my ($BAD,$key_count,$hash_lines)=0;

##########END OF KEY
#Key to Osmorhiza
#10206
#1. Fruit not long-tapered at base, glabrous; leaf 2-pinnate	Osmorhiza occidentalis	VERBATIM NAME: O. occidentalis
#1&prime; Fruit long-tapered into tail at base, bristly; leaf 2&ndash;3-ternate
#2. Involucel conspicuous; corolla &plusmn; green-yellow	Osmorhiza brachypoda	VERBATIM NAME: O. brachypoda
#2&prime; Involucel 0 or vestigial; corolla white or purple (&plusmn; green-white)
#3. Fruit club-like, beakless; rays, pedicels spreading	Osmorhiza depauperata	VERBATIM NAME: O. depauperata
#3&prime; Fruit linear-fusiform or -oblong, beaked; rays, pedicels spreading-ascending
#4. Ovary tip projection conic; disk 0; fruit 12&ndash;25 mm; corolla white	Osmorhiza berteroi	VERBATIM NAME: O. berteroi
#4&prime; Ovary tip projection depressed-conic; disk conspicuous; fruit 8&ndash;15 mm; corolla purple (&plusmn; green-white)	Osmorhiza purpurea	VERBATIM NAME: O. purpurea
##########END OF KEY

# Get today's date in 'YYYY-MM-DD' format
my $today = strftime("%Y-%m-%d", localtime);

open(my $fh, '<:encoding(UTF-8)', $input_file) 
    or die "Could not open file '$input_file' $!";

open(my $out, '>:encoding(UTF-8)', $output_file) 
    or die "Could not open file '$output_file' $!";

# Write SQL header
#print $out "USE ucjeps;\n\n"; # Change database name if needed

my $delimiter = '##########END OF KEY';
my $section_content = '';

while (my $line = <$fh>) {
    $line =~ s/\R$//; # Remove newline characters (\n or \r\n)
	

#if you are updating parts of the keys do not load any keys that have been hand revised
#comment these out if you are loading full version of this text into a blank eflora_no_html table
#	 next if $key_text =~ m|Key to Groups of Carex|g; #carex group keys
#	 next if $key_text =~ m|Key to Groups of Asteraceae|g; #asteraceae group keys
#	 next if $key_text =~ m|Key to Groups of Fabaceae|g; #fabaceae group keys
#	 next if $key_text =~ m|Key to Groups of Eriogonum|g; #eriogonum group keys
#	 next if $key_text =~ m|Key to Groups of Poaceae|g; #poaceae group keys
#	 next if $key_text =~ m|Key to Groups of Salix|g; #salix group keys
#	 next if $key_text =~ m|Key to Groups of Brassicaceae|g; #brassicaceae group keys
#	 next if $key_text =~ m|Key to Groups of Juncus|g; #juncus group keys
#	 next if $key_text =~ m|Key to Groups of Malacothamnus|g; #Malacothamnus group keys
#	 next if $key_text =~ m|Key to Groups of Navarretia|g; #Navarretia group keys
#	next if $key_text =~ m|Key to Groups of Penstemon|g; #Penstemon group keys
#	next if $key_text =~ m|Key to Groups of Phacelia|g; #Phacelia group keys
#	 next if $key_text =~ m|Key to Groups of Trifolium|g; #trifolium group keys
#	 next if $key_text =~ m|Key to Groups of Astragalus|g; #astragalus group keys


    if ($line eq $delimiter) {
        process_section($section_content, $out, $table_name, $today);
        $section_content = ''; # Reset for next section
        ++$key_count;
    } else {
        $section_content .= $line . "\n";
        ++$hash_lines;
    }
}


#When reading the file line-by-line, the script strips the trailing newline temporarily ($line =~ s/\R$//;) so it can cleanly build the section string.
#It explicitly adds a newline back when accumulating: $section_content .= $line . "\n";.
#When extracting the KeyText, it takes lines 3 to the end and joins them back together with newlines: my $key_text = join("\n", @key_text_lines);.
#As a result, any line breaks that exist in your original text file between the start of 1.  and the ##########END OF KEY delimiter will remain intact inside the KeyText database column.


print "SQL loading script successfully generated with upsert logic: $output_file\n";

print <<EOP;
IJM Keys Sep 2016: 899
IJM Keys Jan 2017: 898
IJM Keys Dec 2017: 898
IJM Keys Jan 2018: 898
IJM Keys Apr 2019: 900
IJM Keys Jan 2020: 901
IJM Keys Jan 2021: 901
IJM Keys Mar 2022: 906
IJM Keys Nov 2023: 906
IJM Keys Feb 2025: 903
IJM Keys Dec 2025: 903
IJM Keys Mar 2026: 900
IJM Keys Oct 2026: 1055

Current Numer of keys: $key_count
eflora keys expanded combined lines: $hash_lines

BAD KEYS: $BAD

EOP

close($fh);
close($out);

sub process_section {
    my ($content, $out_fh, $table, $date) = @_;
    my @lines = split(/\n/, $content);
    
    return if scalar(@lines) < 3;
    
    my $title       = $lines[0];
    my $taxon_id    = $lines[1];
    
    my @key_text_lines = @lines[2 .. $#lines];
    my $key_text = join("\n", @key_text_lines);
    
    my $scientific_name = '';
    if ($title =~ /^Key to Groups of\s+(.*):.+$/) {
        $scientific_name = $1;
    } elsif ($title =~ /^Key to Groups of\s+(.*)$/) {
        $scientific_name = $1;
    } elsif ($title =~ /^Key to\s+(.*)$/) {
        $scientific_name = $1;
    } else {
        # Optional: What to do if it doesn't match either pattern
        $scientific_name = $title; # Option A: Default to the full title
        warn "Warning: Title did not match expected pattern: '$title'\n"; # Option B: Print a warning
		++$BAD;
    }
    
    # Escape single quotes and backslashes for SQL safety
    $_ =~ s/\\/\\\\/g, $_ =~ s/'/''/g for ($title, $scientific_name, $taxon_id, $key_text);
    
    my $has_key = 1;
    
    # Print the exact 6 values mapped to the 6 columns explicitly
    print $out_fh "INSERT INTO `$table` (`Title`, `ScientificName`, `TaxonID`, `KeyText`, `HasKey`, `Updated`) VALUES (\n";
    print $out_fh "  '$title',\n";
    print $out_fh "  '$scientific_name',\n";
    print $out_fh "  '$taxon_id',\n";
    print $out_fh "  '$key_text',\n";
    print $out_fh "  $has_key,\n";
    print $out_fh "  '$date'\n";
    print $out_fh ")\n";
    print $out_fh "ON DUPLICATE KEY UPDATE\n";
    print $out_fh "  `Title` = VALUES(`Title`),\n";
    print $out_fh "  `ScientificName` = VALUES(`ScientificName`),\n";
    print $out_fh "  `KeyText` = VALUES(`KeyText`),\n";
    print $out_fh "  `HasKey` = VALUES(`HasKey`),\n";
    print $out_fh "  `Updated` = VALUES(`Updated`);\n\n";
}
