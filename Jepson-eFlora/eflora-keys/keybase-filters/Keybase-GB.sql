SELECT DISTINCT eflora_distributions.ScientificName 
FROM eflora_distributions 
JOIN eflora_taxa ON eflora_distributions.TaxonID = eflora_taxa.TaxonID 
WHERE eflora_taxa.IsTerminalTaxon = 1 
  AND (eflora_distributions.WaI = 1 OR eflora_distributions.SNEexcWaI = 1 OR eflora_distributions.Wrn = 1 OR eflora_distributions.MPexcWrn = 1)
ORDER BY eflora_distributions.ScientificName;
