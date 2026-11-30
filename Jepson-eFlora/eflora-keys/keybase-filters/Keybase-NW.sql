SELECT DISTINCT eflora_distributions.ScientificName 
FROM eflora_distributions 
JOIN eflora_taxa ON eflora_distributions.TaxonID = eflora_taxa.TaxonID 
WHERE eflora_taxa.IsTerminalTaxon = 1 
  AND (eflora_distributions.NCo = 1 OR eflora_distributions.KR = 1 OR eflora_distributions.NCoRI = 1 OR eflora_distributions.NCoRO = 1 OR eflora_distributions.NCoRH = 1)
ORDER BY eflora_distributions.ScientificName;
