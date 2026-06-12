/**
 * @description Controller for inventory dashboard operations and Lightning components.
 * @author Alekhya Ratnala
 */
public with sharing class InventoryController {

  public class InventorySummary {
    @AuraEnabled
    public Integer totalProducts { get; set; }
    @AuraEnabled
    public Integer totalSuppliers { get; set; }
    @AuraEnabled
    public Integer lowStockCount { get; set; }
    @AuraEnabled
    public Decimal inventoryValue { get; set; }
    @AuraEnabled
    public List<Product__c> lowStockProducts { get; set; }
  }

  /**
   * @description Returns dashboard summary metrics for inventory management.
   */
  @AuraEnabled(cacheable=true)
  public static InventorySummary getInventorySummary() {
    try {
      InventorySummary summary = new InventorySummary();
      summary.totalProducts = [SELECT COUNT() FROM Product__c WHERE Status__c = 'Active'];
      summary.totalSuppliers = [SELECT COUNT() FROM Supplier__c];
      summary.lowStockProducts = getLowStockProducts();
      summary.lowStockCount = summary.lowStockProducts.size();
      summary.inventoryValue = calculateInventoryValue();
      return summary;
    } catch (Exception ex) {
      throw new AuraHandledException('Error fetching inventory summary: ' + ex.getMessage());
    }
  }

  /**
   * @description Returns products where quantity is at or below reorder level.
   */
  @AuraEnabled(cacheable=true)
public static List<Product__c> getLowStockProducts() {
    return [
        SELECT
            Id,
            Name,
            Product_Code__c,
            Quantity_Available__c,
            Reorder_Level__c,
            Unit_Price__c
        FROM Product__c
        WHERE Status__c = 'Active'
        ORDER BY Quantity_Available__c ASC
        LIMIT 200
    ];
}

  /**
   * @description Calculates total inventory value (quantity * unit price).
   */
  @AuraEnabled(cacheable=true)
public static Decimal calculateInventoryValue() {
    Decimal totalValue = 0;

    for (Product__c product : [
        SELECT Quantity_Available__c, Unit_Price__c
        FROM Product__c
        WHERE Status__c = 'Active'
    ]) {
        Decimal qty = product.Quantity_Available__c != null
            ? product.Quantity_Available__c
            : 0;

        Decimal price = product.Unit_Price__c != null
            ? product.Unit_Price__c
            : 0;

        totalValue += qty * price;
    }

    return totalValue;
}

  /**
   * @description Returns inventory records with related product details.
   */
  @AuraEnabled(cacheable=true)
  public static List<Inventory__c> getInventoryRecords() {
    return [
      SELECT
        Id,
        Name,
        Product__c,
        Product__r.Name,
        Product__r.Product_Code__c,
        Current_Stock__c,
        Stock_Status__c,
        Last_Updated_Date__c
      FROM Inventory__c
      ORDER BY Last_Updated_Date__c DESC NULLS LAST
      LIMIT 500
    ];
  }
}
