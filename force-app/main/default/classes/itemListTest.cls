@isTest
public class itemListTest {
    
    public static Country__c createCountry(String countryName){
        
        Country__c c = new Country__c(Name =countryName);
        
        insert c;
        return c;        
    }
    
    public static Brand__c createBrand(String brandName){
        
        Brand__c b = new Brand__c(Name =brandName);
        
        insert b;
        return b;        
    }
    
    public static testMethod void validateItemList() {
        
        Setting__c setting= new Setting__c(Name='Main', MerchApproval__c=true, GiftApproval__c=true, approvalTreshold__c=30,orderEmail__c='kelly.steer@imovo.com.mt',minOrderEmail__c='kelly.steer@imovo.com.mt',kambudget__c=20,update_stock_Levels__c='kelly.steer@imovo.com.mt');
        insert setting;
         Supplier__c s = new Supplier__c(Email__c='kelly.steer@imovo.com.mt', GDPR_Approved__c=true, Name='a'); 
        insert s;
       Item_Type__c t= new Item_Type__c(Name='test');
insert t;
        
        Brand__c brandRacebets = createBrand('RaceBets');
        
        Item__c item= new Item__c(Supplier__c= s.Id, Name='test', quantity__c=50, Active__c=true, Model_number__c='qq', price__c=5.50, brand__c=brandRacebets.ID,Item_Type__c=t.Id,Minimum_Level__c=5);
insert item;
        
        itemList controller= new itemList(new ApexPages.StandardController(item));
  
       for(Item__c i : controller.activeItems)
       {
         i.ReOrder_Quantity__c=2;
         update i;  
       } 
        
     PageReference pg= controller.updateStockLevels();
     PageReference pageRef = new PageReference('/resource/1522748152000/itemImport?isdtp=p1');

     Blob csvBlob = blob.valueOf('Model Number,Brand.Name,Country.Name,Price,Type.Name,Category,Description,Supplier.Name,Order,Qty,Min. Order Level,Size,Colour,Expiry Date,Active\nC01223,Betsson,Norway,20,Clothing,Merchandise,Betsson Hoodie - grey size m,Fluid,50,10,Medium,Red,TRUE');

        controller.csv=csvBlob;
         PageReference pg2=controller.importItemsFromCSV();
    
    }
    
  

}