@isTest(SeeAllData=true)
public class itemAttachmentTest {
    
    public static Brand__c createBrand(String brandName){
        
        Brand__c b = new Brand__c(Name =brandName);
        
		insert b;
		return b;        
    }
    
    static testMethod void validateItemAttachment() {
        
        Brand__c raceBets = createBrand('raceBets');
        
          Setting__c setting= new Setting__c(Name='Main', MerchApproval__c=true, GiftApproval__c=true, approvalTreshold__c=30,orderEmail__c='kelly.steer@imovo.com.mt',minOrderEmail__c='kelly.steer@imovo.com.mt',kambudget__c=20,update_stock_Levels__c='kelly.steer@imovo.com.mt');
    	insert setting;
        PageReference pageRef = Page.item;

        Test.setCurrentPage(pageRef);
		Item_Type__c t= new Item_Type__c(Name='test');
		insert t;
        Item__c item= new Item__c(Name='test', quantity__c=50, Active__c=true, Model_number__c='qq', price__c=5.50, brand__c=raceBets.ID,Item_Type__c=t.Id,Minimum_Level__c=5);

     	itemAttachment ic= new itemAttachment(new ApexPages.StandardController(item));
     	ic.it=item;
     	PageReference pg= ic.saveItem();
        
        
        Item__c item1= new Item__c(Name='test2', quantity__c=50, Active__c=true, Model_number__c='qq2', price__c=5.50, brand__c=raceBets.ID,Item_Type__c=t.Id,Minimum_Level__c=5);
    
         ic.it=item1;
         PageReference pg2= ic.saveAndNewItem();
         PageReference pg3= ic.cancelItem();
         Item__c item2 = (Item__c) ic.selectByName('Item__c','where Model_number__c=\'qq2\'');
            
         itemAttachment ic2= new itemAttachment(new ApexPages.StandardController(item));
         ic2.it=item;
         ic2.recordId=item.Id;
         ic2.newItem=false;
         PageReference pg222= ic2.saveItem();
         PageReference pg233= ic2.saveAndNewItem();
         ic2.switch('2');
  
    }
    
  

}