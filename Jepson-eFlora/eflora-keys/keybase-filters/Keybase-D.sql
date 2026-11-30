SELECT DISTINCT eflora_distributions.ScientificName 
FROM eflora_distributions 
JOIN eflora_taxa ON eflora_distributions.TaxonID = eflora_taxa.TaxonID 
WHERE eflora_taxa.IsTerminalTaxon = 1 
  AND (eflora_distributions.DMtns = 1 OR eflora_distributions.DSon = 1 OR eflora_distributions.DMojexcDMtns = 1)
ORDER BY eflora_distributions.ScientificName;
