@isTest(SeeAllData=true)
private class InventoryLimitTest {
    static testMethod void validateInventoryLimit() {
          Setting__c setting= new Setting__c(Name='Main', MerchApproval__c=true, GiftApproval__c=true, approvalTreshold__c=30,orderEmail__c='kelly.steer@imovo.com.mt',minOrderEmail__c='kelly.steer@imovo.com.mt',kambudget__c=20,update_stock_Levels__c='kelly.steer@imovo.com.mt');
    	insert setting;
          Item_Type__c t= new Item_Type__c(Name='test');
insert t;
        Item__c item= new Item__c(Name='test', quantity__c=50, Active__c=true, Model_number__c='qq', price__c=5.50, brand__c='a042400000QNjv9AAD',Item_Type__c=t.Id,Minimum_Level__c=5);
insert item;
     item.Quantity__c=0;
     update item;
        
    }
}