SELECT eflora_distributions.ScientificName 
FROM eflora_distributions 
JOIN eflora_taxa ON eflora_distributions.TaxonID = eflora_taxa.TaxonID 
WHERE eflora_distributions.DSon = 1 AND eflora_taxa.IsTerminalTaxon = 1
ORDER BY eflora_distributions.ScientificName;
