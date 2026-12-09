<?php
// Enable strict error reporting for debugging (remove in production if necessary)
ini_set('display_errors', 1);
ini_set('display_startup_errors', 1);
error_reporting(E_ALL);

// 1. Database Connection via MySQLi
// Replace with your actual host, username, password, and database name
//connect to the database
require '../../herbariadb_data/eflora/config/config_eflora_mysql.php';
$db = mysqli_connect($db_host, $db_user, $db_pw, $db_name);

// Check connection
if (!$db) {
    http_response_code(500);
            echo '<!DOCTYPE html><html lang="en"><head><title>REGION LIST ERROR PAGE - Jepson eFlora</title><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">';
 			echo '<link href="/eflora/common/css/eflora-header.css" rel="stylesheet" type="text/css"><link href="/eflora/common/css/jepson-main.css" rel="stylesheet" type="text/css"></head><body>';
            include($_SERVER['DOCUMENT_ROOT'].'/eflora/common/php/eflora-header.php'); 
    echo '<main id="main-content"><div style="padding: 2rem;"><p>Database connection error. Please try again later.</p></div></main>';
            include($_SERVER['DOCUMENT_ROOT'].'/eflora/common/php/eflora-footer.php');
            echo '</body></html>';
    exit;
}

// Set charset to utf8mb4 for proper text handling
mysqli_set_charset($db, 'utf8mb4');

// 2. Sanitize and Get Input Region
$input_region = isset($_POST['input_region']) ? trim($_POST['input_region']) : (isset($_GET['input_region']) ? trim($_GET['input_region']) : (isset($_REQUEST['region']) ? trim($_REQUEST['region']) : ''));


// Establish lowest level array and hierarchy
$lowest_level_array = array("CCo", "CaRF", "CaRH", "nChI", "sChI", "DMojexcDMtns", "DMtns", "DSon", "KR", "MPexcWrn", "NCo", "NCoRH", "NCoRI", "NCoRO", "PRexcSnJt", "SCo", "SCoRI", "SCoRO", "SNEexcWaI", "nSNF", "cSNF", "sSNF", "nSNH", "cSNH", "sSNH", "ScV", "SnBr", "SnFrB", "SnGb", "SnJV", "SnJt", "Teh", "WTR", "WaI", "Wrn");
$NCoR = array("NCoRO", "NCoRI", "NCoRH");
$CaR = array("CaRF", "CaRH");
$SNF = array("nSNF", "cSNF", "sSNF");
$SNH = array("nSNH", "cSNH", "sSNH");
$SN = array("nSNF", "cSNF", "sSNF", "nSNH", "cSNH", "sSNH", "Teh");
$GV = array("ScV", "SnJV");
$TR = array("WTR", "SnGb", "SnBr");
$ChI = array("nChI", "sChI");
$PR = array("PRexcSnJt", "SnJt");
$SW = array("SCo", "nChI", "sChI", "PRexcSnJt", "SnJt", "WTR", "SnGb", "SnBr");
$SCoR = array("SCoRO", "SCoRI");
$CW = array("SCoRO", "SCoRI", "CCo", "SnFrB");
$NW = array("NCoRO", "NCoRI", "NCoRH", "KR", "NCo");
$MP = array("Wrn", "MPexcWrn");
$SNE = array("WaI", "SNEexcWaI");
$GB = array("Wrn", "MPexcWrn", "WaI", "SNEexcWaI");
$DMoj = array("DMojexcDMtns", "DMtns");
$D = array("DMojexcDMtns", "DMtns", "DSon");
$CA_FP = array("NCoRO", "NCoRI", "NCoRH", "KR", "NCo", "CaRF", "CaRH", "nSNF", "cSNF", "sSNF", "nSNH", "cSNH", "sSNH", "Teh", "ScV", "SnJV", "SCoRO", "SCoRI", "CCo", "SnFrB", "SCo", "nChI", "sChI", "PRexcSnJt", "SnJt", "WTR", "SnGb", "SnBr");

// Map input to array or single string
if (in_array($input_region, $lowest_level_array, true)) {
    $region_array = $input_region;
} else {
    switch ($input_region) {
        case "NCoR": $region_array = $NCoR; break;
        case "CaR":  $region_array = $CaR; break;
        case "SNF":  $region_array = $SNF; break;
        case "SNH":  $region_array = $SNH; break;
        case "SN":   $region_array = $SN; break;
        case "GV":   $region_array = $GV; break;
        case "TR":   $region_array = $TR; break;
        case "ChI":  $region_array = $ChI; break;
        case "PR":   $region_array = $PR; break;
        case "SW":   $region_array = $SW; break;
        case "SCoR": $region_array = $SCoR; break;
        case "CW":   $region_array = $CW; break;
        case "NW":   $region_array = $NW; break;
        case "MP":   $region_array = $MP; break;
        case "SNE":  $region_array = $SNE; break;
        case "GB":   $region_array = $GB; break;
        case "DMoj": $region_array = $DMoj; break;
        case "D":    $region_array = $D; break;
        case "CA_FP":$region_array = $CA_FP; break;
        default:
            echo '<!DOCTYPE html><html lang="en"><head><title>REGION LIST ERROR PAGE - Jepson eFlora</title><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">';
 			echo '<link href="/eflora/common/css/eflora-header.css" rel="stylesheet" type="text/css"><link href="/eflora/common/css/jepson-main.css" rel="stylesheet" type="text/css"></head><body>';
            include($_SERVER['DOCUMENT_ROOT'].'/eflora/common/php/eflora-header.php'); 
            echo '<main id="main-content" tabindex="-1">';
            echo '<div class="eflora-container" style="padding: 2rem; max-width: 800px; margin: 0 auto;">';
            echo '<h1 style="color: #b30000; font-size: 1.75rem;">Invalid Region Selected</h1>';
            echo '<p>Input region "<strong>' . htmlspecialchars($input_region, ENT_QUOTES, 'UTF-8') . '</strong>" is not valid.</p>';
            echo '<p><a href="/eflora/tools/" style="padding: 0.75rem 1.5rem; background-color: #0056b3; color: #fff; text-decoration: none; border-radius: 4px; display: inline-block; min-height: 44px;">Return to the eFlora tools page</a></p>';
            echo '</div></main>';
            include($_SERVER['DOCUMENT_ROOT'].'/eflora/common/php/eflora-footer.php');
            echo '</body></html>';
            mysqli_close($db);
            exit;
    }
}

// 3. Construct Safe MariaDB "WHERE" Clause using Whitelisting
$allowed_columns = $lowest_level_array; 

if (is_array($region_array)) {
    $clauses = [];
    foreach ($region_array as $col) {
        if (in_array($col, $allowed_columns, true)) {
            // Secure backtick wrapping using whitelisted elements only
            $clauses[] = "d.`" . mysqli_real_escape_string($db, $col) . "` IS NOT NULL";
        }
    }
    $where_clause = "WHERE (" . implode(" OR ", $clauses) . ")";
} else {
    if (in_array($region_array, $allowed_columns, true)) {
        $where_clause = "WHERE d.`" . mysqli_real_escape_string($db, $region_array) . "` IS NOT NULL";
    } else {
        $where_clause = "WHERE 1=0"; 
    }
}

// 4. Execute Query in MariaDB
$sql = "SELECT t.ScientificName AS ScientificName, t.TaxonID AS TaxonID
        FROM eflora_taxa t
        LEFT OUTER JOIN eflora_distributions d ON t.TaxonID = d.TaxonID
        {$where_clause}
        ORDER BY ScientificName ASC";

$result = mysqli_query($db, $sql);

$results = [];
if ($result) {
    while ($row = mysqli_fetch_assoc($result)) {
        $results[] = $row;
    }
}

?>

<!DOCTYPE html>
<html lang="en">
<head>
    <title>Region List Search Page - eFlora Tools</title> 
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Search California vascular plants by scientific name in the Jepson eFlora database.">
    
    <!-- Standardized CSS Links -->
    <link href="/eflora/common/css/eflora-header.css" rel="stylesheet" type="text/css">
    <link href="/eflora/common/css/jepson-main.css" rel="stylesheet" type="text/css">
    <link href="/eflora/icpn/common/css/icpn.css" rel="stylesheet" type="text/css">

    <link rel="shortcut icon" href="/eflora/common/images/JepsonLogoSmall.png" type="image/x-icon" />

    <!-- Google tag (gtag.js) -->
    <script async src="https://www.googletagmanager.com/gtag/js?id=G-T5YC99QF6Q"></script>
    <script>
      window.dataLayer = window.dataLayer || [];
      function gtag(){dataLayer.push(arguments);}
      gtag('js', new Date());
      gtag('config', 'G-T5YC99QF6Q');
    </script>
</head>

<body>

<?php
// 5. Output Result Page (Including Website Header/Footer & WCAG 2.2 AAA Accessibility Structure)
 include($_SERVER['DOCUMENT_ROOT'].'/eflora/common/php/eflora-header.php');
?>

<main id="main-content" tabindex="-1" style="padding: 2rem 1rem; max-width: 1000px; margin: 0 auto; font-family: Arial, sans-serif;">
    <nav aria-label="Breadcrumb" style="margin-bottom: 1.5rem;">
        <a href="/eflora/tools/" style="color: #004085; text-decoration: underline;">&larr; Back to eFlora Tools</a>
    </nav>

    <h1 style="font-size: 2rem; color: #1a1a1a; margin-bottom: 1rem;">
        Checklist for Jepson eFlora Region: <?php echo htmlspecialchars($input_region, ENT_QUOTES, 'UTF-8'); ?>
    </h1>

    <p style="font-size: 1.1rem; color: #333; margin-bottom: 2rem;">
        Found <strong><?php echo count($results); ?></strong> taxa matching region <code><?php echo htmlspecialchars($input_region, ENT_QUOTES, 'UTF-8'); ?></code>.
    </p>

    <?php if (count($results) > 0): ?>
        <ul style="list-style-type: none; padding: 0; margin: 0;">
            <?php foreach ($results as $row): ?>
                <li style="margin-bottom: 0.75rem;">
                    <a href="/eflora/eflora_display.php?tid=<?php echo urlencode($row['TaxonID']); ?>" 
                       style="font-size: 1.1rem; color: #003366; text-decoration: underline; line-height: 1.6; padding: 4px 0; display: inline-block; min-height: 44px; align-content: center;">
                        <em><?php echo htmlspecialchars($row['ScientificName'], ENT_QUOTES, 'UTF-8'); ?></em>
                    </a>
                </li>
            <?php endforeach; ?>
        </ul>
    <?php else: ?>
        <div style="padding: 1.5rem; background-color: #f8f9fa; border: 1px solid #ddd; border-radius: 4px;" role="region" aria-label="No results message">
            <p style="margin: 0; color: #333;">No taxa records were found associated with this region.</p>
        </div>
    <?php endif; ?>

    <!-- Feedback CTA -->
    <section class="feedback-section center-text">
        <a class="googleForm" href="https://docs.google.com/forms/d/e/1FAIpQLSc_wrQXqB9gNPrOgUTZ9WN38Ub08JlmgaIha7Ua99sHGzMntA/viewform">
            Send us your feedback! Community input helps improve the Jepson eFlora.
        </a>
    </section>
</main>

<?php 
mysqli_close($db);
//Standardized Footer 
include($_SERVER['DOCUMENT_ROOT'].'/eflora/common/php/eflora-footer.php');
?>


</body>
</html>
