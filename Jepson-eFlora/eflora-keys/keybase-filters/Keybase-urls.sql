SELECT CONCAT(eflora_taxa.ScientificName, ',https://herbariadb.berkeley.edu/eflora/eflora_display.php?tid=', eflora_taxa.TaxonID)
FROM eflora_taxa 
ORDER BY eflora_taxa.ScientificName;
