@isTest
public class TestContactControllerExtensionClass{
    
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
    
    public static Contact createContact(String lastName, String RecordTypeID, Country__c country, Brand__c brand, String valueSegment, Account a){
        
        Contact c = new Contact(LastName = lastName, Country__c = country.ID, Brand_Name__c = brand.ID, Value_Segment__c = valueSegment, RecordTypeId = RecordTypeID, AccountId = a.ID, Accept_Personal_Contact__c = 'No' );
        
        insert c;
        return c;
    }
    
    public static Account createAccount(String name, String RecordTypeID){
        
        Account a = new Account(Name = name, RecordTypeId = RecordTypeID);
        
        insert a;
        return a;
    }
    
    public static testMethod void TestContactControllerExtension(){
        
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();

        Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
        Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'VIP',a);
        
    	//Contact c = [SELECT Id FROM Contact WHERE Email = 'tasha.attard@betssongroup.com'LIMIT 1];
    	ApexPages.StandardController controller = new ApexPages.StandardController(c);
   
       	ContactControllerExtension contcontroller = new ContactControllerExtension(controller);
    	contcontroller.Dismiss();
    	
    	System.assertEquals(c.Display_Segment_Update_Alert__c, false);

    }
}