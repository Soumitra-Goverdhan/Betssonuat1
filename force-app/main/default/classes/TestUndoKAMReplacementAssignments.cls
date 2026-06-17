@isTest
public class TestUndoKAMReplacementAssignments {
    
    public static User createUser(String alias, String FirstName, String lastName, String email,String DeveloperName, Boolean IntroductionNotification, Boolean ExclusionNotification, String username){
        
        Profile p = [Select Id from Profile where Name=:'System Administrator'];
        UserRole r = new UserRole(DeveloperName = DeveloperName, Name = 'MyCustomRole');
		insert r;
        
        User u = new User(UserRoleId = r.Id, Alias = alias, Email=email,EmailEncodingKey='UTF-8',FirstName = FirstName, LastName=lastName, LanguageLocaleKey='en_US', LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', UserName=username, Receive_Introduction_Notification__c = IntroductionNotification, Receive_Exit_Self_Exclusion_Notification__c = ExclusionNotification);
        insert u;
        return u;
    }
    
    public static Brand__c createBrand(String brandName){
        
        Brand__c b = new Brand__c(Name =brandName);
        
		insert b;
		return b;        
    }
    
    public static Country__c createCountry(String countryName){
        
        Country__c c = new Country__c(Name =countryName);
        
		insert c;
		return c;        
    }
    
    @isTest
    public static void testNoContacts(){
        
        Test.startTest();

        User u = new User();   
        u = createUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testclass@betssongroup.com');
        
        System.runAs(u){
		
            KAM_Profile__c kpParent = new KAM_Profile__c ();
            kpParent.KAM__c = u.id;
            kpParent.Start_Date__c = Date.today();
            kpParent.Manage_VIP_Customers__c = true;
            kpParent.Manage_VIP_Key_Account_Customers__c = true;
            kpParent.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
            insert kpParent;
            
            KAM_Profile__c kp = new KAM_Profile__c();
            kp.KAM__c = u.id;
            kp.Start_Date__c = Date.today();
            kp.Manage_VIP_Customers__c = true;
            kp.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
            kp.Parent_KAM_Profile__c = kpParent.Id;
            insert kp;
            
              
            UndoKAMReplacementAssignments.ReplaceKAM(New ID[]{kp.Id});
            Test.stopTest();
            
            List<Contact> contacts = [SELECT Id, Owner_Unvailable__c, Brand_Name__c, KAM_Profile__c, OwnerId, Value_Segment__c, Country__c FROM Contact WHERE KAM_Profile__c = :kp.Parent_KAM_Profile__c AND Is_Managed__c = true];
            System.assertEquals(0, contacts.size());
        }
	}
	
    @isTest
	public static void testNoBrand(){
      	Test.startTest();

        User u = new User(); 
        Brand__c brand = new Brand__c();
        Brand__c betsafe = new Brand__c();
        Country__c country = new Country__c();
        u = createUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testclass@betssongroup.com');
        
        System.runAs(u){
            brand = createBrand('NordicBet');
            betsafe = createBrand('Betsafe');
            country = createCountry('Norway');
      	
            //Brand__c brand = [SELECT Id FROM Brand__c WHERE Name = 'NordicBet'];
            //Brand__c betsafe = [SELECT Id FROM Brand__c WHERE Name = 'Betsafe'];
            
            //Country__c country = [SELECT Id FROM Country__c WHERE Name = 'Norway'];
            
            KAM_Profile__c kpParent = new KAM_Profile__c ();
            kpParent.KAM__c = u.id;
            kpParent.Start_Date__c = Date.today();
            kpParent.Manage_VIP_Customers__c = true;
            kpParent.Manage_VIP_Key_Account_Customers__c = true;
            kpParent.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
            insert kpParent;
            
            KAM_Profile__c kp = new KAM_Profile__c();
            kp.KAM__c = u.id;
            kp.Start_Date__c = Date.today();
            kp.Manage_VIP_Customers__c = true;
            kp.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
            kp.Parent_KAM_Profile__c = kpParent.Id;
            insert kp;
       
            KAM_Profile_Country__c kpc = new KAM_Profile_Country__c();
            kpc.Country__c = country.Id;
            kpc.KAM_Profile__c = kp.Id;
            insert kpc;
            
            // contact c to remain assigned to kp
            Contact c= new Contact();
            c.FirstName = 'Madeleine';
            c.LastName = 'Test Markne';
            c.Brand_Name__c = betsafe.Id;
            c.Country__c = country.Id;
            c.OwnerId = u.id;
            c.KAM_Profile__c = kpParent.Id;
            c.Value_Segment__c = 'VIP';
            c.Is_Managed__c = true;
            insert c;
              
            UndoKAMReplacementAssignments.ReplaceKAM(New ID[]{kp.Id});
            Test.stopTest();
            
            List<KAM_Profile_Brand__c> kpb = [SELECT Brand__c FROM KAM_Profile_Brand__c WHERE KAM_Profile__c = :kp.Id];
            System.assertEquals(0, kpb.size());
        }
    }
    
     @isTest
     public static void testNoCountries(){
        Test.startTest();

        User u = new User(); 
        Brand__c brand = new Brand__c();
        Brand__c betsafe = new Brand__c();
        Country__c country = new Country__c();
        u = createUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testclass@betssongroup.com');
        
        System.runAs(u){
            brand = createBrand('NordicBet');
            betsafe = createBrand('Betsafe');
            country = createCountry('Norway');
      	
      	//Brand__c brand = [SELECT Id FROM Brand__c WHERE Name = 'NordicBet'];
        //Brand__c betsafe = [SELECT Id FROM Brand__c WHERE Name = 'Betsafe'];
        
        //Country__c country = [SELECT Id FROM Country__c WHERE Name = 'Norway'];
		
		KAM_Profile__c kpParent = new KAM_Profile__c ();
		kpParent.KAM__c = u.id;
        kpParent.Start_Date__c = Date.today();
        kpParent.Manage_VIP_Customers__c = true;
        kpParent.Manage_VIP_Key_Account_Customers__c = true;
        kpParent.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
        insert kpParent;
        
		KAM_Profile__c kp = new KAM_Profile__c();
        kp.KAM__c = u.id;
        kp.Start_Date__c = Date.today();
        kp.Manage_VIP_Customers__c = true;
        kp.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
        kp.Parent_KAM_Profile__c = kpParent.Id;
        insert kp;
   
        KAM_Profile_Brand__c kpb = new KAM_Profile_Brand__c();
        kpb.Brand__c = brand.Id;
        kpb.KAM_Profile__c = kp.Id;
        insert kpb; 
        
        // contact c to remain assigned to kp
        Contact c= new Contact();
        c.FirstName = 'Madeleine';
        c.LastName = 'Test Markne';
        c.Brand_Name__c = betsafe.Id;
        c.Country__c = country.Id;
        c.OwnerId = u.id;
        c.KAM_Profile__c = kpParent.Id;
        c.Value_Segment__c = 'VIP';
        c.Is_Managed__c = true;
        insert c;
          
        UndoKAMReplacementAssignments.ReplaceKAM(New ID[]{kp.Id});
        Test.stopTest();
        
        List<KAM_Profile_Country__c> kpc = [SELECT Country__c FROM KAM_Profile_Country__c WHERE KAM_Profile__c = :kp.Id];
        System.assertEquals(0, kpc.size());
        }    
     }
     
     @IsTest
     public static void testReassignmentNoTasks() {
        Test.startTest();

        User u = new User(); 
        Brand__c nordicBet = new Brand__c();
        Brand__c betsafe = new Brand__c();
        Country__c country = new Country__c();
        u = createUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testclass@betssongroup.com');
        
        System.runAs(u){
            nordicBet = createBrand('NordicBet');
            betsafe = createBrand('Betsafe');
            country = createCountry('Norway');
            
        //Brand__c nordicBet = [SELECT Id FROM Brand__c WHERE Name = 'NordicBet'];
        //Brand__c betsafe = [SELECT Id FROM Brand__c WHERE Name = 'Betsafe'];
        
        //Country__c country = [SELECT Id FROM Country__c WHERE Name = 'Norway'];
		
		KAM_Profile__c kpParent = new KAM_Profile__c ();
		kpParent.KAM__c = u.id;
        kpParent.Start_Date__c = Date.today();
        kpParent.Manage_VIP_Customers__c = true;
        kpParent.Manage_VIP_Key_Account_Customers__c = true;
        kpParent.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
        insert kpParent;
		
		
		KAM_Profile_Brand__c kpParentb = new KAM_Profile_Brand__c();
        kpParentb.Brand__c = betsafe.Id;
        kpParentb.KAM_Profile__c = kpParent.Id;
        insert kpParentb; 
        
        KAM_Profile_Brand__c kpParentb2 = new KAM_Profile_Brand__c();
        kpParentb2.Brand__c = nordicBet.Id;
        kpParentb2.KAM_Profile__c = kpParent.Id;
        insert kpParentb2; 
        
        KAM_Profile_Country__c kpParentc = new KAM_Profile_Country__c();
        kpParentc.Country__c = country.Id;
        kpParentc.KAM_Profile__c = kpParent.Id;
        insert kpParentc;
		
		
		KAM_Profile__c kp = new KAM_Profile__c();
        kp.KAM__c = u.id;
        kp.Start_Date__c = Date.newInstance(2017,11,20);
        kp.End_Date__c = Date.today();
        kp.Manage_VIP_Customers__c = true;
        kp.Manage_VIP_Key_Account_Customers__c = true;
        kp.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
        kp.Parent_KAM_Profile__c = kpParent.Id;
        insert kp;
   
        KAM_Profile_Brand__c kpb = new KAM_Profile_Brand__c();
        kpb.Brand__c = betsafe.Id;
        kpb.KAM_Profile__c = kp.Id;
        insert kpb; 
        
        KAM_Profile_Brand__c kpb2 = new KAM_Profile_Brand__c();
        kpb2.Brand__c = nordicBet.Id;
        kpb2.KAM_Profile__c = kp.Id;
        insert kpb2; 
        
        KAM_Profile_Country__c kpc = new KAM_Profile_Country__c();
        kpc.Country__c = country.Id;
        kpc.KAM_Profile__c = kp.Id;
        insert kpc;

        Contact c= new Contact();
        c.FirstName = 'Madeleine';
        c.LastName = 'Test Markne';
        c.Brand_Name__c = betsafe.Id;
        c.Country__c = country.Id;
        c.OwnerId = u.id;
        c.KAM_Profile__c =kpParent.Id;
        c.Value_Segment__c = 'VIP';
        c.Is_Managed__c = true;
        insert c;
        
         
        Contact c2= new Contact();
        c2.FirstName = 'A';
        c2.LastName = 'bc';
        c2.Brand_Name__c = nordicBet.Id;
        c2.Country__c = country.Id;
        c2.OwnerId = u.id;
        c2.KAM_Profile__c = kpParent.Id;
        c2.Value_Segment__c = 'VIP_Diamond';
        c2.Is_Managed__c = true;
        insert c2;
          
          
             
        Contact c3= new Contact();
        c3.FirstName = 'B';
        c3.LastName = 'Afdsafds';
        c3.Brand_Name__c = betsafe.Id;
        c3.Country__c = country.Id;
        c3.OwnerId = u.id;
        c3.KAM_Profile__c = kpParent.Id;
        c3.Value_Segment__c = 'VIP_KeyAccount';
        c3.Is_Managed__c = true;
        insert c3;
          
          
        UndoKAMReplacementAssignments.ReplaceKAM(New ID[]{kp.Id});
        Test.stopTest();
        
        Contact con1 = [SELECT Owner_Unvailable__c, OwnerId FROM Contact WHERE Id = :c.Id];
        System.AssertEquals(u.id, con1.OwnerId);
        System.AssertEquals(false, con1.Owner_Unvailable__c);
        
        Contact con2 = [SELECT Owner_Unvailable__c, OwnerId FROM Contact WHERE Id = :c2.Id];
        System.AssertEquals(u.id, con2.OwnerId);
        System.AssertEquals(false, con2.Owner_Unvailable__c);
        
        Contact con3 = [SELECT Owner_Unvailable__c, OwnerId FROM Contact WHERE Id = :c3.Id];
        System.AssertEquals(u.id, con3.OwnerId);
        System.AssertEquals(false, con3.Owner_Unvailable__c);
        }
    }
    
     @IsTest
     public static void testReassignmentYesTasks() {
        Test.startTest();

        User u = new User(); 
        Brand__c nordicBet = new Brand__c();
        Brand__c betsafe = new Brand__c();
        Country__c country = new Country__c();
        u = createUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testclass@betssongroup.com');
        
        System.runAs(u){
            nordicBet = createBrand('NordicBet');
            betsafe = createBrand('Betsafe');
            country = createCountry('Norway');
            
            //Brand__c nordicBet = [SELECT Id FROM Brand__c WHERE Name = 'NordicBet'];
            //Brand__c betsafe = [SELECT Id FROM Brand__c WHERE Name = 'Betsafe'];
            
            //Country__c country = [SELECT Id FROM Country__c WHERE Name = 'Norway'];
            
            KAM_Profile__c kpParent = new KAM_Profile__c ();
            kpParent.KAM__c = u.id;
            kpParent.Start_Date__c = Date.today();
            kpParent.Manage_VIP_Customers__c = true;
            kpParent.Manage_VIP_Key_Account_Customers__c = true;
            kpParent.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
            insert kpParent;
            
            
            KAM_Profile_Brand__c kpParentb = new KAM_Profile_Brand__c();
            kpParentb.Brand__c = betsafe.Id;
            kpParentb.KAM_Profile__c = kpParent.Id;
            insert kpParentb; 
            
            KAM_Profile_Brand__c kpParentb2 = new KAM_Profile_Brand__c();
            kpParentb2.Brand__c = nordicBet.Id;
            kpParentb2.KAM_Profile__c = kpParent.Id;
            insert kpParentb2; 
            
            KAM_Profile_Country__c kpParentc = new KAM_Profile_Country__c();
            kpParentc.Country__c = country.Id;
            kpParentc.KAM_Profile__c = kpParent.Id;
            insert kpParentc;
            
            
            KAM_Profile__c kp = new KAM_Profile__c();
            kp.KAM__c = u.id;
            kp.Start_Date__c = Date.newInstance(2017,11,20);
            kp.End_Date__c = Date.today();
            kp.Manage_VIP_Customers__c = true;
            kp.Manage_VIP_Key_Account_Customers__c = true;
            kp.RecordTypeId = Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
            kp.Parent_KAM_Profile__c = kpParent.Id;
            insert kp;
       
            KAM_Profile_Brand__c kpb = new KAM_Profile_Brand__c();
            kpb.Brand__c = betsafe.Id;
            kpb.KAM_Profile__c = kp.Id;
            insert kpb; 
            
            KAM_Profile_Brand__c kpb2 = new KAM_Profile_Brand__c();
            kpb2.Brand__c = nordicBet.Id;
            kpb2.KAM_Profile__c = kp.Id;
            insert kpb2; 
            
            KAM_Profile_Country__c kpc = new KAM_Profile_Country__c();
            kpc.Country__c = country.Id;
            kpc.KAM_Profile__c = kp.Id;
            insert kpc;          
                 
            Contact c3= new Contact();
            c3.FirstName = 'B';
            c3.LastName = 'Afdsafds';
            c3.Brand_Name__c = betsafe.Id;
            c3.Country__c = country.Id;
            c3.OwnerId = u.id;
            c3.KAM_Profile__c = kpParent.Id;
            c3.Value_Segment__c = 'VIP_KeyAccount';
            c3.Is_Managed__c = true;
            insert c3;
              
            Task t1 = new Task();
            t1.WhoId = c3.Id;
            t1.Status = 'Open';
            t1.OwnerId = u.id;
            t1.Category__c = 'Inactivity';
            insert t1;
              
            UndoKAMReplacementAssignments.ReplaceKAM(New ID[]{kp.Id});
            Test.stopTest();
            
            Contact con3= [SELECT Owner_Unvailable__c, OwnerId FROM Contact WHERE Id = :c3.Id];
            System.AssertEquals(u.id, con3.OwnerId);
            System.AssertEquals(false, con3.Owner_Unvailable__c);
            
            Task t2 = [SELECT Id, WhoId, OwnerId FROM Task WHERE WhoId = :c3.Id];
            System.AssertEquals(u.id, t2.OwnerId);
        }
    }
}