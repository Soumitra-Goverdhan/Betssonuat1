@isTest
public class TestContactStatusControllerExtension {
    
    public static Account createAccount(String name, String RecordTypeID){
        
        Account a = new Account(Name = name, RecordTypeId = RecordTypeID);
        
        insert a;
        return a;
    }
    
    public static Contact createContact(String lastName, String RecordTypeID, Country__c country, Brand__c brand, String valueSegment, Account a){
        
        Contact c = new Contact(LastName = lastName, Country__c = country.ID, Brand_Name__c = brand.ID, Value_Segment__c = valueSegment, RecordTypeId = RecordTypeID, AccountId = a.ID, Accept_Personal_Contact__c = 'No' );
        
        insert c;
        return c;
    }
    
    public static User createUser(String alias, String FirstName, String lastName, String email,String DeveloperName, String username){
        
        Profile p = [Select Id from Profile where Name=:'System Administrator'];
        UserRole r = new UserRole(DeveloperName = DeveloperName, Name = 'MyCustomRole');
		insert r;
        
        User u = new User(UserRoleId = r.Id, Alias = alias, Email=email,EmailEncodingKey='UTF-8',FirstName = FirstName, LastName=lastName, LanguageLocaleKey='en_US', LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', UserName=username);
        insert u;
        return u;
    }
    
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
	
    @isTest
    public static void TestRedStatusVIPDiamond(){
          
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
          
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            countryMalta = createCountry('Malta');
        	brandRaceBets = createBrand('Racebets');
            
            Account a = createAccount('Tester',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            a.Preferred_Contact_Channel__c = 'Email';
      		a.Contact_Channel_Exclusive__c = true;
            update a;
            
            Contact c = createContact('Agius1',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'VIP_diamond',a);
            c.OwnerId = dylanUser.ID;
            c.Is_Managed__c = true; 
            c.Email = 'dylan.agius@betssongroup.com';		
            c.User_Account_Status__c = 'Active';
            
            update c;
            
            ApexPages.StandardController controller = new ApexPages.StandardController(c);
   
            ContactStatusControllerExtension contcontroller = new ContactStatusControllerExtension(controller);
            
            System.assertEquals(contcontroller.getStatusRed(), false);
            System.assertEquals(contcontroller.getValueSegGreen(), true);
            System.assertEquals(contcontroller.getValueSegRed(), false);
            System.assertEquals(contcontroller.getPreferredContactMethod(), 'Email');
            System.assertEquals(contcontroller.getCheckExclusivity(), true);
        }
        /* 
        Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
      	//Account a  = [SELECT Id FROM Account WHERE Id = '0012400001I7wQ4AAJ'];
      	a.Name = 'Test Test';
      	a.Preferred_Contact_Channel__c = 'Email';
      	a.Contact_Channel_Exclusive__c = true;
      	
      	update a;
      	
      	
      	Contact c= new Contact();
     	c.FirstName = 'Test';
     	c.LastName = 'Test';
     	c.OwnerId = '00524000007TYghAAG';
     	c.Is_Managed__c = true; 
     	c.Email = 'tasha.attard@betssongroup.com';		
     	c.User_Account_Status__c = 'Active';
      	c.Value_Segment__c = 'VIP_Diamond';
		c.AccountId = a.Id;
		
		insert c;
		
    	ApexPages.StandardController controller = new ApexPages.StandardController(c);
   
       	ContactStatusControllerExtension contcontroller = new ContactStatusControllerExtension(controller);
      	
      	System.assertEquals(contcontroller.getStatusRed(), false);
      	System.assertEquals(contcontroller.getValueSegGreen(), true);
      	System.assertEquals(contcontroller.getValueSegRed(), false);
      	System.assertEquals(contcontroller.getPreferredContactMethod(), 'Email');
      	System.assertEquals(contcontroller.getCheckExclusivity(), true);*/
      	
      }
      
      @isTest
      public static void TestRedStatusVIPKeyAcc(){
          
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
          
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            countryMalta = createCountry('Malta');
        	brandRaceBets = createBrand('Racebets');
            
            Account a = createAccount('Tester',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            a.Preferred_Contact_Channel__c = 'Email';
      		a.Contact_Channel_Exclusive__c = false;
            update a;
            
            Contact c = createContact('Agius1',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'VIP_KeyAccount',a);
            c.OwnerId = dylanUser.ID;
            c.Is_Managed__c = true; 
            c.Email = 'dylan.agius@betssongroup.com';		
            c.User_Account_Status__c = 'ExceedNumberOfFailedLogins';
            
            update c;
            
            ApexPages.StandardController controller = new ApexPages.StandardController(c);
   
            ContactStatusControllerExtension contcontroller = new ContactStatusControllerExtension(controller);
            
            System.assertEquals(contcontroller.getStatusRed(), false);
            System.assertEquals(contcontroller.getValueSegGreen(), true);
            System.assertEquals(contcontroller.getValueSegRed(), false);
            System.assertEquals(contcontroller.getCheckExclusivity(), false);
        }
      	/*
      	Account a  = [SELECT Id FROM Account WHERE Id = '0012400001I7wQ4AAJ'];
      	a.Name = 'Test Test';
      	a.Contact_Channel_Exclusive__c = false;
      	update a;
      	
      	Contact c= new Contact();
     	c.FirstName = 'Test';
     	c.LastName = 'Test';
     	c.OwnerId = '00524000007TYghAAG';
     	c.Is_Managed__c = true; 
     	c.Email = 'tasha.attard@betssongroup.com';		
     	c.User_Account_Status__c = 'ExceedNumberOfFailedLogins';
      	c.Value_Segment__c = 'VIP_KeyAccount';
		c.AccountId = a.Id;

		insert c;
    
    	ApexPages.StandardController controller = new ApexPages.StandardController(c);
   
       	ContactStatusControllerExtension contcontroller = new ContactStatusControllerExtension(controller);
      	
      	System.assertEquals(contcontroller.getStatusRed(), false);
      	System.assertEquals(contcontroller.getValueSegGreen(), true);
      	System.assertEquals(contcontroller.getValueSegRed(), false);
      	System.assertEquals(contcontroller.getCheckExclusivity(), false);*/
      }
    
      @isTest
      public static void TestNotRedStatusRedSeg(){
           
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
          
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            countryMalta = createCountry('Malta');
        	brandRaceBets = createBrand('Racebets');
            
            Account a = createAccount('Tester',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            a.Preferred_Contact_Channel__c = 'Email';
      		a.Contact_Channel_Exclusive__c = true;
            update a;
            
            Contact c = createContact('Agius1',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'Normal',a);
            c.OwnerId = dylanUser.ID;
            c.Is_Managed__c = true; 
            c.Email = 'dylan.agius@betssongroup.com';		
            c.User_Account_Status__c = 'Deactivated';
            
            update c;
            
            Customer_Segment__c cs= new Customer_Segment__c();
            cs.Is_Current__c = true;
            cs.Contact__c = c.Id;
            insert cs; 
            
            ApexPages.StandardController controller = new ApexPages.StandardController(c);
       
            ContactStatusControllerExtension contcontroller = new ContactStatusControllerExtension(controller);
            
            System.assertEquals(contcontroller.getStatusRed(), true);
            System.assertEquals(contcontroller.getValueSegGreen(), false);
            System.assertEquals(contcontroller.getValueSegRed(), true);
            System.assertEquals(contcontroller.getUpdatedValueSegmentDate(),null);
        }
      	
      	/*Account a  = [SELECT Id FROM Account WHERE Id = '0012400001I7wQ4AAJ'];
      	a.Name = 'Test Test';    
      	update a;
      
      	Contact c= new Contact();
     	c.FirstName = 'Test';
     	c.LastName = 'Test';
     	c.OwnerId = '00524000007TYghAAG';
     	c.Is_Managed__c = true; 
     	c.Email = 'tasha.attard@betssongroup.com';		
     	c.User_Account_Status__c = 'Deactivated';
      	c.Value_Segment__c = 'Normal';
		c.AccountId = a.Id;
		insert c;
    	
    	Customer_Segment__c cs= new Customer_Segment__c();
      	cs.Is_Current__c = true;
      	cs.Contact__c = c.Id;
      	insert cs; 
    	
    	ApexPages.StandardController controller = new ApexPages.StandardController(c);
   
       	ContactStatusControllerExtension contcontroller = new ContactStatusControllerExtension(controller);
      	
      	System.assertEquals(contcontroller.getStatusRed(), true);
      	System.assertEquals(contcontroller.getValueSegGreen(), false);
      	System.assertEquals(contcontroller.getValueSegRed(), true);
      	System.assertEquals(contcontroller.getUpdatedValueSegmentDate(),null);*/
      	
      }
      
      @isTest
      public static void TestCustomerSegment(){
          
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
          
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            countryMalta = createCountry('Malta');
        	brandRaceBets = createBrand('Racebets');
            
            Account a = createAccount('Tester',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            a.Preferred_Contact_Channel__c = 'Email';
      		a.Contact_Channel_Exclusive__c = true;
            update a;
            
            Contact c = createContact('Agius1',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'Normal',a);
            c.OwnerId = dylanUser.ID;
            c.Is_Managed__c = true; 
            c.Email = 'dylan.agius@betssongroup.com';		
            c.User_Account_Status__c = 'Deactivated';
            
            update c;
            
            Customer_Segment__c cs= new Customer_Segment__c();
            cs.Is_Current__c = true;
            cs.Effective_Start_Date__c = Date.newInstance(2017, 2, 23);
            cs.Contact__c = c.Id;
            insert cs; 
            
            ApexPages.StandardController controller = new ApexPages.StandardController(c);
   
            ContactStatusControllerExtension contcontroller = new ContactStatusControllerExtension(controller);
            
            System.assertEquals(contcontroller.getStatusRed(), true);
            System.assertEquals(contcontroller.getValueSegGreen(), false);
            System.assertEquals(contcontroller.getValueSegRed(), true);
            System.assertEquals(contcontroller.getUpdatedValueSegmentDate(), Date.newInstance(2017, 2, 23));
        }
      	/*
      	Account a  = [SELECT Id FROM Account WHERE Id = '0012400001I7wQ4AAJ'];
      	a.Name = 'Test Test';    
      	update a;
      
      	Contact c= new Contact();
     	c.FirstName = 'Test';
     	c.LastName = 'Test';
     	c.OwnerId = '00524000007TYghAAG';
     	c.Is_Managed__c = true; 
     	c.Email = 'tasha.attard@betssongroup.com';		
     	c.User_Account_Status__c = 'Deactivated';
      	c.Value_Segment__c = 'Normal';
		c.AccountId = a.Id;
		insert c;
    	
    	Customer_Segment__c cs= new Customer_Segment__c();
      	cs.Is_Current__c = true;
      	cs.Effective_Start_Date__c = Date.newInstance(2017, 2, 23);
      	cs.Contact__c = c.Id;
      	insert cs; 
         	
    	
    	ApexPages.StandardController controller = new ApexPages.StandardController(c);
   
       	ContactStatusControllerExtension contcontroller = new ContactStatusControllerExtension(controller);
      	
      	System.assertEquals(contcontroller.getStatusRed(), true);
      	System.assertEquals(contcontroller.getValueSegGreen(), false);
      	System.assertEquals(contcontroller.getValueSegRed(), true);
      	System.assertEquals(contcontroller.getUpdatedValueSegmentDate(), Date.newInstance(2017, 2, 23));*/
      }
    
      
    
}