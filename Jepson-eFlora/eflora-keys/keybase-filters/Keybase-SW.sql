SELECT DISTINCT eflora_distributions.ScientificName 
FROM eflora_distributions 
JOIN eflora_taxa ON eflora_distributions.TaxonID = eflora_taxa.TaxonID 
WHERE eflora_taxa.IsTerminalTaxon = 1 
  AND (eflora_distributions.SCo = 1 OR eflora_distributions.nChI = 1 OR eflora_distributions.sChI = 1 OR eflora_distributions.WTR = 1 OR eflora_distributions.SnBr = 1 OR eflora_distributions.SnGB = 1 OR eflora_distributions.SnJt = 1 OR eflora_distributions.PRexcSnJt = 1)
ORDER BY eflora_distributions.ScientificName;
