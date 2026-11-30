SELECT DISTINCT eflora_distributions.ScientificName 
FROM eflora_distributions 
JOIN eflora_taxa ON eflora_distributions.TaxonID = eflora_taxa.TaxonID 
WHERE eflora_taxa.IsTerminalTaxon = 1 
  AND (eflora_distributions.Teh = 1 OR eflora_distributions.nSNH = 1 OR eflora_distributions.cSNH = 1 OR eflora_distributions.sSNH = 1 OR eflora_distributions.nSNF = 1 OR eflora_distributions.cSNF = 1 OR eflora_distributions.sSNF = 1)
ORDER BY eflora_distributions.ScientificName;
