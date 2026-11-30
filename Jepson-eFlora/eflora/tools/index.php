

<!DOCTYPE html>
 
<html lang="en">  
<head>

<title>Jepson eFlora Tools Page</title> 
<meta charset="UTF-8">
<meta name="description" content="The Jepson eFlora is the foremost authority on the native and naturalized vascular plants of California. For plants occurring in wildlands or otherwise outside of cultivation, the Jepson eFlora contains taxonomic treatments, distribution maps, illustrations, photographs, and identification keys."  />
	<meta name="keywords" content="Jepson eFlora, Jepson Flora Project, California Flora, Flora of California, Vascular Plants of California">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<link href="/eflora/common/css/jepson-main.css" rel="stylesheet" type="text/css">
	<link href="/eflora/common/css/eflora-header.css" rel="stylesheet" type="text/css">

	<link rel="shortcut icon" href="/eflora/common/images/JepsonLogoSmall.png" type="image/x-icon">

<!-- Google tag (gtag.js) -->
<script async src="//www.googletagmanager.com/gtag/js?id=G-T5YC99QF6Q"></script>
<script>
  window.dataLayer = window.dataLayer || [];
  function gtag(){dataLayer.push(arguments);}
  gtag('js', new Date());

  gtag('config', 'G-T5YC99QF6Q');
</script>
</head>

<body>

<!-- Begin banner -->
<?php include($_SERVER['DOCUMENT_ROOT'].'/eflora/common/php/eflora-header.php'); ?>  
<!-- End banner -->

    <main id="main-content" class="eflora-main">

        <section class="intro-copy">
            <h1>Jepson eFlora Key Tools Page</h1>

    <!-- return home link -->
<div class="center-text" style="margin-top: 30px;">
    <a href="/eflora/" style="font-weight: bold;">&larr; Return to the <i>Jepson eFlora</i> Resource Portal</a>
</div>

<h2>Jepson eFlora Resource Links</h2>
  <ul>
	  <li><a href="https://herbaria.berkeley.edu/floras/jepson-eflora/jepson-eflora-abbreviations-and-symbols/"><b>Jepson eFlora Abbreviations and Symbols</b></a> </li>
	  <li><a href="https://herbaria.berkeley.edu/floras/jepson-eflora/jepson-eflora-conventions/"><b>Jepson eFlora Convention</b></a> </li>
	  <li><a href="https://herbaria.berkeley.edu/floras/jepson-eflora/jepson-eflora-glossary/"><b>Jepson eFlora Glossary</b></a> </li>
  	  <li><a href="https://herbaria.berkeley.edu/floras/jepson-eflora/jepson-eflora-philosophy/"><b>Jepson eFlora Philosophy</a></b> </li>
	  <li><a href="https://herbaria.berkeley.edu/floras/jepson-eflora/jepson-eflora-editorial-policy/"><b>Jepson eFlora Editorial Policy</b></a> </li>
	  <li><a href="https://herbaria.berkeley.edu/floras/jepson-eflora/jepson-eflora-staff-and-editors/"><b>Jepson eFlora Staff and Editors</b></a> </li>
</ul>

<h2>Statistics and species lists</h2>
<ol>
<li><a href="/eflora/IJM_stats.php">Summary statistics</a></li>
<li><a href="TJM_name_words.txt">Jepson Manual name words:</a>  Import this list of names to build custom dictionaries (for example, for <b>Microsoft Word</b>).</li>
<li>Generate a list of taxa by bioregion (e.g., all species inferred from the eFlora to be present in the White and Inyo mountains)</li>


<form action="/eflora/region_list.php" method="GET" style="margin: 1rem 0;">
    <div style="display: flex; flex-direction: column; max-width: 400px; gap: 0.5rem;">
        <label for="region-select" style="font-weight: bold; font-size: 1.1rem; color: #1a1a1a;">
            Select Jepson eFlora Region:
        </label>
        
        <select id="region-select" name="input_region" style="padding: 0.75rem; font-size: 1rem; border: 2px solid #ccc; border-radius: 4px; min-height: 44px; background-color: #fff; color: #000;">
            <option value="CA_FP">CA-FP</option>
            <option value="NW">&nbsp;&nbsp;NW</option>
            <option value="NCo">&nbsp;&nbsp;&nbsp;&nbsp;NCo</option>
            <option value="NCoR">&nbsp;&nbsp;&nbsp;&nbsp;NCoR</option>
            <option value="NCoRO">&nbsp;&nbsp;&nbsp;&nbsp;NCoRO</option>
            <option value="NCoRI">&nbsp;&nbsp;&nbsp;&nbsp;NCoRI</option>
            <option value="NCoRH">&nbsp;&nbsp;&nbsp;&nbsp;NCoRH</option>
            <option value="KR">&nbsp;&nbsp;&nbsp;&nbsp;KR</option>
            <option value="CaR">&nbsp;&nbsp;CaR</option>
            <option value="CaRF">&nbsp;&nbsp;&nbsp;&nbsp;CaRF</option>
            <option value="CaRH">&nbsp;&nbsp;&nbsp;&nbsp;CaRH</option>
            <option value="SN">&nbsp;&nbsp;SN</option>
            <option value="SNF">&nbsp;&nbsp;&nbsp;&nbsp;SNF</option>
            <option value="nSNF">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;nSNF</option>
            <option value="cSNF">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;cSNF</option>
            <option value="sSNF">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;sSNF</option>
            <option value="SNH">&nbsp;&nbsp;&nbsp;&nbsp;SNH</option>
            <option value="nSNH">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;nSNH</option>
            <option value="cSNH">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;cSNH</option>
            <option value="sSNH">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;sSNH</option>
            <option value="Teh">&nbsp;&nbsp;&nbsp;&nbsp;Teh</option>
            <option value="GV">&nbsp;&nbsp;GV</option>
            <option value="ScV">&nbsp;&nbsp;&nbsp;&nbsp;ScV</option>
            <option value="SnJV">&nbsp;&nbsp;&nbsp;&nbsp;SnJV</option>
            <option value="CW">&nbsp;&nbsp;CW</option>
            <option value="SCoR">&nbsp;&nbsp;&nbsp;&nbsp;SCoR</option>
            <option value="SCoRO">&nbsp;&nbsp;&nbsp;&nbsp;SCoRO</option>
            <option value="SCoRI">&nbsp;&nbsp;&nbsp;&nbsp;SCoRI</option>
            <option value="CCo">&nbsp;&nbsp;&nbsp;&nbsp;CCo</option>
            <option value="SnFrB">&nbsp;&nbsp;&nbsp;&nbsp;SnFrB</option>
            <option value="SW">&nbsp;&nbsp;SW</option>
            <option value="SCo">&nbsp;&nbsp;&nbsp;&nbsp;SCo</option>
            <option value="ChI">&nbsp;&nbsp;&nbsp;&nbsp;ChI</option>
            <option value="nChI">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;nChI</option>
            <option value="sChI">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;sChI</option>
            <option value="PR">&nbsp;&nbsp;&nbsp;&nbsp;PR</option>
            <option value="PRexcSnJt">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;PR exc SnJt</option>
            <option value="SnJt">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SnJt</option>
            <option value="TR">&nbsp;&nbsp;&nbsp;&nbsp;TR</option>
            <option value="WTR">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;WTR</option>
            <option value="SnGb">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SnGb</option>
            <option value="SnBr">&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;SnBr</option>
            <option value="GB">GB</option>
            <option value="MP">&nbsp;&nbsp;MP</option>
            <option value="Wrn">&nbsp;&nbsp;&nbsp;&nbsp;Wrn</option>
            <option value="MPexcWrn">&nbsp;&nbsp;&nbsp;&nbsp;MP exc Wrn</option>
            <option value="SNE">&nbsp;&nbsp;SNE</option>
            <option value="WaI">&nbsp;&nbsp;&nbsp;&nbsp;W&amp;I</option>
            <option value="SNEexcWaI">&nbsp;&nbsp;&nbsp;&nbsp;SNE exc W&amp;I</option>
            <option value="D">D</option>
            <option value="DMoj">&nbsp;&nbsp;DMoj</option>
            <option value="DMojexcDMtns">&nbsp;&nbsp;&nbsp;&nbsp;DMoj exc DMtns</option>
            <option value="DMtns">&nbsp;&nbsp;&nbsp;&nbsp;DMtns</option>
            <option value="DSon">&nbsp;&nbsp;DSon</option>
        </select>

        <input type="submit" value="Submit bioregion" style="margin-top: 0.5Krem; padding: 0.75rem 1.5rem; background-color: #003366; color: #fff; font-size: 1rem; font-weight: bold; border: none; border-radius: 4px; cursor: pointer; min-height: 44px; min-width: 44px;">
    </div>
</form>
<!--What changed and why:-->
<!--name="input_region": Changed from name=region to match the $input_region variable expected by your PHP script.-->
<!--Explicit <label for="region-select">: WCAG 2.2 requires all form controls to have an accessible label so screen readers can announce what the dropdown is for.-->
<!--Touch Targets (min-height: 44px): The submit button and dropdown box are styled to be at least 44x44 pixels, satisfying WCAG mobile target sizing rules.-->
</ol>

<h2>Retrieve names from eFlora</h2>
	
	<table border=0>
			<tr>
			<td class="pageSubheading">Please Note: Hold down the Ctrl (windows) / Command (Mac) button to select multiple options.<br /><br /><br /></td> 
			</tr>
			
			<tr>
			<td class="pageSubheading">For best results, select one or more scientific name fields first (Genus & Species, Name without authors, Name with authors), then select one or more additional fields.</td>
			</tr>

		<tr><td>
			nativity | family | genus | species | species_author | infraspecific_rank | infraspecific_epithet | infraspecific_author | name_minus_authors | name_plus_authors | expanded_name | synonyms | common_names | TJM1/TJM2 | major_clade
		</td>
		</tr>

		<tr>
		<td valign="top"  >
			<FORM action="/cgi-bin/eflora/get_JM_name_data" method="GET">
			<P>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
			<SELECT NAME="fields" size=16 multiple>
<OPTION VALUE="0" SELECTED>All data</option>
<OPTION VALUE="1">Nativity
<OPTION VALUE="2">Family
<OPTION VALUE="3">Genus
<OPTION VALUE="4">Species
<OPTION VALUE="5">Species author
<OPTION VALUE="6">Infraspecific rank
<OPTION VALUE="7">Infraspecific epithet
<OPTION VALUE="8">Infraspecific author
<OPTION VALUE="9">Name without authors
<OPTION VALUE="10">Name with authors
<OPTION VALUE="11">Name with expanded authorship
<OPTION VALUE="12">Synonyms
<OPTION VALUE="13">Common names
<OPTION VALUE="14">Use in TJM1
<OPTION VALUE="15">Major clade
			</SELECT>	

		<table border=0>
			<tr>
				<td class="pageSubheading">Native taxa only </td>
				<td class="pageSubheading" bgcolor="#eeeeee">Naturalized taxa only</td>
				<td class="pageSubheading">All taxa</td>
			</tr>
			<tr>
						<td class="pageSubheading" valign="top" align="center">
						<input type="radio" name="nativity" value="1">
						</td>
						<td class="pageSubheading" valign="top" align="center" bgcolor="#eeeeee">
						<input type="radio" name="nativity" value="2">
						<br>
						</td>
						<td class="pageSubheading" valign="top" align="center">
						<input type="radio" name="nativity" value="0">
						</td>
			</tr>
			<tr>
				<td>
					<input TYPE="submit" VALUE="Retrieve names" >&nbsp;&nbsp;&nbsp;&nbsp;			
					</FORM>
				</td>
			</tr>
		</table>
		</td>
		</tr>
	</table>


<h2>Tools comparing TJM (1993) to TJM2 (2012): </h2>
<ol>
	<li class="pageAuthorLine"><a href="/archive/tjm93/JMtoJMII.html">Dynamic concordance:</a> Use this search tool to look up names that were accepted in <em>The Jepson Manual</em> (1993). The return page will indicate how (or if) the name is treated in the <em>eFlora</em> (e.g., if it was accepted, excluded, or listed as a synonym under a newly adopted name). </li>
	<li class="pageAuthorLine"> <a href="/archive/tjm93/superseded_names.html">Superseded names with authors:</a> Browse this list of names from <em>The Jepson Manual</em> (1993) that are no longer recognized in the <em>eFlora</em></li>
	<li class="pageAuthorLine"> <a href="/archive/tjm93/superseded_names_noauts.html">Superseded names no authors:</a> Browse this list of names from <em>The Jepson Manual</em> (1993) that are no longer recognized in the <em>eFlora</em></li>
	<li class="pageAuthorLine"><a href="/archive/tjm93/IJM_family_dispo.html">Comparison of recognition and composition of families:</a> Learn about changes in families and genera.</li>
</ol>

    <!-- Feedback Area -->
    <section class="feedback-area center-text">
        <a class="googleForm" href="https://docs.google.com/forms/d/e/1FAIpQLSc_wrQXqB9gNPrOgUTZ9WN38Ub08JlmgaIha7Ua99sHGzMntA/viewform">
            Send us your feedback! Community input helps improve the Jepson eFlora.
        </a>
    </section>

    <!-- FOOTER SECTION -->
    <!-- CITATION -->
    <footer class="treatment-citation" style="margin-top:40px; padding: 20px; background: #eee; border-left: 5px solid var(--ef-blue);">
        <p><strong>Citation:</strong> Jepson Flora Project (eds.) <?php echo date("Y"); ?>, <i><?php echo $ScientificName; ?></i>, in <em>Jepson eFlora</em>, accessed on <?php echo date("F d, Y"); ?>.</p>
    </footer>

</main>

<!-- Footer -->
<?php include($_SERVER['DOCUMENT_ROOT'].'/eflora/common/php/eflora-footer.php'); ?>

</body>
</html>

