<?php
/**
 * Cafe Management System
 * AWS VPC Two-Tier Web Application
 * 
 * @author jonesagastin20
 * @version 1.0.0
 * @date December 2025
 */

// Include database configuration
require_once 'db_config.php';

// Initialize variables
$message = '';
$messageType = '';

// Handle form submissions
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    
    // Add new menu item
    if (isset($_POST['add_item'])) {
        $item_name = trim($_POST['item_name'] ?? '');
        $price = floatval($_POST['price'] ?? 0);
        $category = $_POST['category'] ?? '';
        
        // Validate inputs
        if (empty($item_name)) {
            $message = 'Please enter an item name.';
            $messageType = 'error';
        } elseif ($price <= 0) {
            $message = 'Please enter a valid price.';
            $messageType = 'error';
        } elseif (!in_array($category, ['Beverage', 'Food', 'Dessert'])) {
            $message = 'Please select a valid category.';
            $messageType = 'error';
        } else {
            // Prepare and execute insert query
            $stmt = $conn->prepare("INSERT INTO menu_items (item_name, price, category) VALUES (?, ?, ?)");
            $stmt->bind_param("sds", $item_name, $price, $category);
            
            if ($stmt->execute()) {
                $message = "Item '{$item_name}' added successfully!";
                $messageType = 'success';
            } else {
                $message = 'Error adding item: ' . $conn->error;
                $messageType = 'error';
            }
            $stmt->close();
        }
    }
    
    // Delete menu item
    if (isset($_POST['delete_item'])) {
        $item_id = intval($_POST['item_id'] ?? 0);
        
        if ($item_id > 0) {
            $stmt = $conn->prepare("DELETE FROM menu_items WHERE id = ?");
            $stmt->bind_param("i", $item_id);
            
            if ($stmt->execute()) {
                $message = 'Item deleted successfully!';
                $messageType = 'success';
            } else {
                $message = 'Error deleting item: ' . $conn->error;
                $messageType = 'error';
            }
            $stmt->close();
        }
    }
}

// Fetch all menu items
$menu_items = [];
$result = $conn->query("SELECT * FROM menu_items ORDER BY category, item_name");
if ($result) {
    while ($row = $result->fetch_assoc()) {
        $menu_items[] = $row;
    }
}

// Group items by category
$grouped_items = [];
foreach ($menu_items as $item) {
    $grouped_items[$item['category']][] = $item;
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Cafe Management System - Manage your cafe menu items with ease">
    <title>☕ Cafe Management System | AWS VPC Demo</title>
    <link rel="stylesheet" href="styles.css">
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
</head>
<body>
    <div class="container">
        <!-- Header Section -->
        <header class="header">
            <div class="logo">
                <span class="logo-icon">☕</span>
                <h1>Cafe Management System</h1>
            </div>
            <p class="subtitle">AWS VPC Two-Tier Architecture Demo</p>
            <div class="badges">
                <span class="badge badge-aws">AWS EC2</span>
                <span class="badge badge-php">PHP 8.2</span>
                <span class="badge badge-mysql">MySQL</span>
            </div>
        </header>

        <!-- Message Display -->
        <?php if ($message): ?>
        <div class="message message-<?php echo $messageType; ?>">
            <?php echo htmlspecialchars($message); ?>
        </div>
        <?php endif; ?>

        <!-- Add Item Form -->
        <section class="card form-section">
            <h2>📝 Add New Menu Item</h2>
            <form method="POST" action="" class="add-form">
                <div class="form-row">
                    <div class="form-group">
                        <label for="item_name">Item Name</label>
                        <input type="text" id="item_name" name="item_name" placeholder="e.g., Cappuccino" required>
                    </div>
                    <div class="form-group">
                        <label for="price">Price (₹)</label>
                        <input type="number" id="price" name="price" placeholder="0.00" step="0.01" min="0.01" required>
                    </div>
                    <div class="form-group">
                        <label for="category">Category</label>
                        <select id="category" name="category" required>
                            <option value="">Select Category</option>
                            <option value="Beverage">🍵 Beverage</option>
                            <option value="Food">🍔 Food</option>
                            <option value="Dessert">🍰 Dessert</option>
                        </select>
                    </div>
                </div>
                <button type="submit" name="add_item" class="btn btn-primary">
                    ➕ Add Item
                </button>
            </form>
        </section>

        <!-- Menu Display -->
        <section class="card menu-section">
            <h2>📋 Current Menu</h2>
            
            <?php if (empty($menu_items)): ?>
            <div class="empty-state">
                <span class="empty-icon">🍽️</span>
                <p>No menu items yet. Add your first item above!</p>
            </div>
            <?php else: ?>
            
            <div class="menu-stats">
                <div class="stat">
                    <span class="stat-value"><?php echo count($menu_items); ?></span>
                    <span class="stat-label">Total Items</span>
                </div>
                <div class="stat">
                    <span class="stat-value"><?php echo count($grouped_items); ?></span>
                    <span class="stat-label">Categories</span>
                </div>
            </div>

            <?php foreach ($grouped_items as $category => $items): ?>
            <div class="category-section">
                <h3 class="category-title">
                    <?php 
                    $icons = ['Beverage' => '🍵', 'Food' => '🍔', 'Dessert' => '🍰'];
                    echo ($icons[$category] ?? '📦') . ' ' . htmlspecialchars($category);
                    ?>
                    <span class="category-count">(<?php echo count($items); ?>)</span>
                </h3>
                <div class="menu-grid">
                    <?php foreach ($items as $item): ?>
                    <div class="menu-item">
                        <div class="item-info">
                            <h4 class="item-name"><?php echo htmlspecialchars($item['item_name']); ?></h4>
                            <span class="item-price">₹<?php echo number_format($item['price'], 2); ?></span>
                        </div>
                        <div class="item-meta">
                            <span class="item-date">Added: <?php echo date('d M Y', strtotime($item['created_at'])); ?></span>
                        </div>
                        <form method="POST" action="" class="delete-form" onsubmit="return confirm('Are you sure you want to delete this item?');">
                            <input type="hidden" name="item_id" value="<?php echo $item['id']; ?>">
                            <button type="submit" name="delete_item" class="btn btn-delete">
                                🗑️ Delete
                            </button>
                        </form>
                    </div>
                    <?php endforeach; ?>
                </div>
            </div>
            <?php endforeach; ?>
            
            <?php endif; ?>
        </section>

        <!-- Footer -->
        <footer class="footer">
            <div class="footer-content">
                <p>
                    <strong>AWS VPC Two-Tier Architecture</strong><br>
                    Public Subnet (10.0.1.0/24) • EC2 Instance • LAMP Stack
                </p>
                <p class="footer-meta">
                    Server: <?php echo gethostname(); ?> | 
                    PHP: <?php echo phpversion(); ?> | 
                    Time: <?php echo date('Y-m-d H:i:s'); ?>
                </p>
            </div>
            <div class="footer-links">
                <a href="https://github.com/yourusername/aws-vpc-cafe-management-system" target="_blank">GitHub</a>
                <span>•</span>
                <a href="https://aws.amazon.com/vpc/" target="_blank">AWS VPC</a>
            </div>
        </footer>
    </div>

    <script>
        // Auto-hide messages after 5 seconds
        document.addEventListener('DOMContentLoaded', function() {
            const messages = document.querySelectorAll('.message');
            messages.forEach(function(msg) {
                setTimeout(function() {
                    msg.style.opacity = '0';
                    setTimeout(function() {
                        msg.style.display = 'none';
                    }, 300);
                }, 5000);
            });
        });
    </script>
</body>
</html>
<?php
// Close database connection
$conn->close();
?>
