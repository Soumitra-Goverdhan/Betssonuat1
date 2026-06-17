/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
public class TestKAMReplacementAssignments {
    
    public static User createUser(String alias, String FirstName, String lastName, String email,String DeveloperName, String username){
        
        Profile p = [Select Id from Profile where Name=:'System Administrator'];
        UserRole r = new UserRole(DeveloperName = DeveloperName, Name = 'MyCustomRole');
		insert r;
        
        User u = new User(UserRoleId = r.Id, Alias = alias, Email=email,EmailEncodingKey='UTF-8',FirstName = FirstName, LastName=lastName, LanguageLocaleKey='en_US', LocaleSidKey='en_US', ProfileId = p.Id,TimeZoneSidKey='America/Los_Angeles', UserName=username);
        insert u;
        return u;
    }
    
    public static KAM_Profile__c createKAMProfile(User u, String RecordTypeID ,Boolean ManageVIPCustomers, Boolean ManageVIPKeyAccountCustomer, Boolean ManageVIPDiamondsCustomers,Boolean active){
        
        KAM_Profile__c k = new KAM_Profile__c(KAM__c = u.ID, RecordTypeId = RecordTypeID, Manage_VIP_Customers__c = ManageVIPCustomers, Manage_VIP_Key_Account_Customers__c = ManageVIPKeyAccountCustomer, Manage_VIP_Diamonds_Customers__c = ManageVIPDiamondsCustomers, Active__c = active);
        insert k;
        return k;
    }
    
     public static Country__c createCountry(String countryName){
        
        Country__c c = new Country__c(Name =countryName);
        
		insert c;
		return c;        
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
    
    public static Brand__c createBrand(String brandName){
        
        Brand__c b = new Brand__c(Name =brandName);
        
		insert b;
		return b;        
    }
    
    public static KAM_Profile_Country__c createKAMProfileCountry (KAM_Profile__c kp, Country__c country){
        
        KAM_Profile_Country__c kpc = new KAM_Profile_Country__c();
        kpc.Country__c = country.Id;
        kpc.KAM_Profile__c = kp.Id;
        
        insert kpc;
        return kpc;
    }
    
    public static KAM_Profile_Brand__c createKAMProfileBrand(KAM_Profile__c kp, Brand__c brand){
         
        KAM_Profile_Brand__c kbc = new KAM_Profile_Brand__c();
        kbc.Brand__c = brand.Id;
        kbc.KAM_Profile__c = kp.Id;
        
        insert kbc;
        return kbc;
    }
    
    
    
    public static Task createTask(Contact c, String status, User u, String category, String recordTypeId){
        
        Task t = new Task();
        t.WhoId = c.Id;
        t.Status = status;
        t.OwnerId = u.id;
        t.Category__c = category;
        t.RecordTypeId = recordtypeID;
        
        insert t;
        return t;
        
    }
    
    @isTest
	public static void testNoContacts(){
        
        Test.startTest();
        
        Brand__c brand = new Brand__c();
        Brand__c betsafe = new Brand__c();
        Country__c country = new Country__c();
        Country__c country2 = new Country__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile__c KAMJason = new KAM_Profile__c();
        KAM_Profile__c KAMCCRM = new KAM_Profile__c();
        
        User jasonUser = createUser('jVel', 'Jason', 'Vella', 'jason.vella@imovo.com.mt', 'MyCustomRole1', 'jason.vella.testclass@imovo.com.mt');
        System.runAs(jasonUser){
           KAMJason  = createKAMProfile(jasonUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,True,True);
        }
         
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
                
            KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
            KAMDylan.Parent_KAM_Profile__c = KAMJason.Id;
            update KAMDylan;
        }
        
        KAMReplacementAssignments.ReplaceKAM(New ID[]{KAMDylan.Id});
        List<Contact> contacts = [SELECT Id, Owner_Unvailable__c, Brand_Name__c, KAM_Profile__c, OwnerId, Value_Segment__c, Country__c FROM Contact WHERE KAM_Profile__c = :KAMDylan.Parent_KAM_Profile__c AND Is_Managed__c = true];
        System.assertEquals(0, contacts.size());
        
		Test.stopTest();
        
		/*Test.startTest();
		KAM_Profile__c kp = new KAM_Profile__c();
        kp.KAM__c = '00524000007TYghAAG';
        kp.Start_Date__c = Date.today();
        kp.Manage_VIP_Customers__c = true;
        kp.RecordTypeId = '01224000000gTCNAA2';
        kp.Parent_KAM_Profile__c = 'a0E2400000iKaU2EAK';
        insert kp;
        
          
        KAMReplacementAssignments.ReplaceKAM(New ID[]{kp.Id});
        Test.stopTest();
        
        List<Contact> contacts = [SELECT Id, Owner_Unvailable__c, Brand_Name__c, KAM_Profile__c, OwnerId, Value_Segment__c, Country__c FROM Contact WHERE KAM_Profile__c = :kp.Parent_KAM_Profile__c AND Is_Managed__c = true];
        System.assertEquals(0, contacts.size());*/
	}
    
    @isTest
    public static void testNoBrand(){
        
      	Test.startTest();
        
        Brand__c betsafe = new Brand__c();
        Country__c country = new Country__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile__c KAMJason = new KAM_Profile__c(); 
        KAM_Profile__c KAMJonathan = new KAM_Profile__c();
        
        User jonathanUser = createUser('JCam', 'Jonathan', 'Camilleri', 'jonathan.camilleri@betssongroup.com', 'MyCustomRole3', 'jonathan.camilleri.testclass@betssongroup.com');
        System.runAs(jonathanUser){
           KAMJason  = createKAMProfile(jonathanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,True,True);
        }
        
        User jasonUser = createUser('jVel', 'Jason', 'Vella', 'jason.vella@imovo.com', 'MyCustomRole1', 'jason.vella.testclass@imovo.com.mt');
        System.runAs(jasonUser){
           KAMJason  = createKAMProfile(jasonUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,True,True);
        }
         
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            country = createCountry('Norway');
            betsafe = createBrand('Betsafe');
                
            KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
            KAMDylan.Parent_KAM_Profile__c = KAMJason.Id;
            update KAMDylan;
            
            KAM_Profile_Country__c KAMDylanCountry = createKAMProfileCountry(KAMDylan, country);
            
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, betsafe,'VIP',a);
            c.OwnerId = jonathanUser.id;
            c.KAM_Profile__c = KAMJonathan.id;
            c.Is_Managed__c = True;
            update c;
            
            KAMReplacementAssignments.ReplaceKAM(New ID[]{KAMDylan.Id});
        	Test.stopTest();
        
        	List<KAM_Profile_Brand__c> kpb = [SELECT Brand__c FROM KAM_Profile_Brand__c WHERE KAM_Profile__c = :KAMDylan.Id];
        	System.assertEquals(0, kpb.size());
        }
      	
      	/*Brand__c brand = [SELECT Id FROM Brand__c WHERE Name = 'NordicBet'];
        Brand__c betsafe = [SELECT Id FROM Brand__c WHERE Name = 'Betsafe'];
        
        Country__c country = [SELECT Id FROM Country__c WHERE Name = 'Norway'];
		
		KAM_Profile__c kp = new KAM_Profile__c();
        kp.KAM__c = '00524000007TYghAAG';
        kp.Start_Date__c = Date.today();
        kp.Manage_VIP_Customers__c = true;
        kp.RecordTypeId = '01224000000gTCNAA2';
        kp.Parent_KAM_Profile__c = 'a0E2400000iKy6nEAC';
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
        c.OwnerId = '00524000007TqeTAAS';
        c.KAM_Profile__c = 'a0E2400000iKaU2EAK';
        c.Value_Segment__c = 'VIP';
        c.Is_Managed__c = true;
        insert c;
          
        KAMReplacementAssignments.ReplaceKAM(New ID[]{kp.Id});
        Test.stopTest();
        
        List<KAM_Profile_Brand__c> kpb = [SELECT Brand__c FROM KAM_Profile_Brand__c WHERE KAM_Profile__c = :kp.Id];
        System.assertEquals(0, kpb.size());*/
    }
    
     static testmethod void testNoCountries(){
         
        Test.startTest();
        
        Brand__c brand = new Brand__c();
        Brand__c betsafe = new Brand__c();
        Country__c country = new Country__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile__c KAMJason = new KAM_Profile__c(); 
        KAM_Profile__c KAMJonathan = new KAM_Profile__c();
        
        User jonathanUser = createUser('JCam', 'Jonathan', 'Camilleri', 'jonathan.camilleri@betssongroup.com', 'MyCustomRole3', 'jonathan.camilleri.testclass@betssongroup.com');
        System.runAs(jonathanUser){
           KAMJason  = createKAMProfile(jonathanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,True,True);
        }
        
        User jasonUser = createUser('jVel', 'Jason', 'Vella', 'jason.vella@imovo.com', 'MyCustomRole1', 'jason.vella.testclass@imovo.com.mt');
        System.runAs(jasonUser){
           KAMJason  = createKAMProfile(jasonUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,True,True);
        }
         
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            country = createCountry('Norway');
            brand = createBrand('betsafe');
            betsafe = createBrand('NordicBet');
                
            KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
            KAMDylan.Parent_KAM_Profile__c = KAMJason.Id;
            update KAMDylan;
            
            KAM_Profile_Brand__c KAMDylanCountry = createKAMProfileBrand(KAMDylan, brand);
            
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, betsafe,'VIP',a);
            c.OwnerId = jonathanUser.id;
            c.KAM_Profile__c = KAMJonathan.id;
            c.Is_Managed__c = True;
            update c;
            
            KAMReplacementAssignments.ReplaceKAM(New ID[]{KAMDylan.Id});
        	Test.stopTest();
        
        	List<KAM_Profile_Country__c> kpc = [SELECT Country__c FROM KAM_Profile_Country__c WHERE KAM_Profile__c = :KAMDylan.Id];
        	System.assertEquals(0, kpc.size());
        }
         
        /*Test.startTest();
      	
      	Brand__c brand = [SELECT Id FROM Brand__c WHERE Name = 'NordicBet'];
        Brand__c betsafe = [SELECT Id FROM Brand__c WHERE Name = 'Betsafe'];
        
        Country__c country = [SELECT Id FROM Country__c WHERE Name = 'Norway'];
		
		KAM_Profile__c kp = new KAM_Profile__c();
        kp.KAM__c = '00524000007TYghAAG';
        kp.Start_Date__c = Date.today();
        kp.Manage_VIP_Customers__c = true;
        kp.RecordTypeId = '01224000000gTCNAA2';
        kp.Parent_KAM_Profile__c = 'a0E2400000iKy6nEAC';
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
        c.OwnerId = '00524000007TqeTAAS';
        c.KAM_Profile__c = 'a0E2400000iKaU2EAK';
        c.Value_Segment__c = 'VIP';
        c.Is_Managed__c = true;
        insert c;
          
        KAMReplacementAssignments.ReplaceKAM(New ID[]{kp.Id});
        Test.stopTest();
        
        List<KAM_Profile_Country__c> kpc = [SELECT Country__c FROM KAM_Profile_Country__c WHERE KAM_Profile__c = :kp.Id];
        System.assertEquals(0, kpc.size());*/
           
     }
     
    static testMethod void testReassignmentNoTasks() {
        
        Test.startTest();
        
        Brand__c nordicBet = new Brand__c();
        Brand__c betsafe = new Brand__c();
        Country__c country = new Country__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile__c KAMJason = new KAM_Profile__c(); 
        
        User jasonUser = createUser('jVel', 'Jason', 'Vella', 'jason.vella@imovo.com', 'MyCustomRole1', 'jason.vella.testclass@imovo.com.mt');
        System.runAs(jasonUser){
           KAMJason  = createKAMProfile(jasonUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,True,True);
        }
         
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            country = createCountry('Norway');
            betsafe = createBrand('betsafe');
            nordicBet = createBrand('NordicBet');
                
            KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
            KAMDylan.Parent_KAM_Profile__c = KAMJason.Id;
            update KAMDylan;
            
            KAM_Profile_Brand__c KAMDylanBrand = createKAMProfileBrand(KAMDylan, nordicBet);
            KAM_Profile_Brand__c KAMDylanBrand2 = createKAMProfileBrand(KAMDylan, betsafe);
            KAM_Profile_Country__c KAMDylanCountry2 = createKAMProfileCountry(KAMDylan, country);
            
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, betsafe,'VIP',a);
            c.OwnerId = jasonUser.id;
            c.KAM_Profile__c = KAMJason.id;
            c.Is_Managed__c = True;
            update c;
            
            Contact c2 = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, nordicBet,'VIP_Diamond',a);
            c2.OwnerId = jasonUser.id;
            c2.KAM_Profile__c = KAMJason.id;
            c2.Is_Managed__c = True;
            update c2;
            
            Contact c3 = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, betsafe,'VIP_KeyAccount',a);
            c3.OwnerId = jasonUser.id;
            c3.KAM_Profile__c = KAMJason.id;
            c3.Is_Managed__c = True;
            update c3;
            
            KAMReplacementAssignments.ReplaceKAM(New ID[]{KAMDylan.Id});
        	Test.stopTest();
            
            Contact con1 = [SELECT Owner_Unvailable__c, OwnerId FROM Contact WHERE Id = :c.Id];
            System.AssertEquals(dylanUser.ID, con1.OwnerId);
            System.AssertEquals(true, con1.Owner_Unvailable__c);
            
            Contact con2 = [SELECT Owner_Unvailable__c, OwnerId FROM Contact WHERE Id = :c2.Id];
            System.AssertEquals(jasonUser.ID, con2.OwnerId);
            System.AssertEquals(false, con2.Owner_Unvailable__c);
            
        }
    	
        /*Test.startTest();
        Brand__c nordicBet = [SELECT Id FROM Brand__c WHERE Name = 'NordicBet'];
        Brand__c betsafe = [SELECT Id FROM Brand__c WHERE Name = 'Betsafe'];
        
        Country__c country = [SELECT Id FROM Country__c WHERE Name = 'Norway'];
		
		KAM_Profile__c kp = new KAM_Profile__c();
        kp.KAM__c = '00524000007TYghAAG';
        kp.Start_Date__c = Date.today();
        kp.Manage_VIP_Customers__c = true;
        kp.Manage_VIP_Key_Account_Customers__c = true;
        kp.RecordTypeId = '01224000000gTCNAA2';
        kp.Parent_KAM_Profile__c = 'a0E2400000iKaU2EAK';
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
        c.OwnerId = '00524000007TqeTAAS';
        c.KAM_Profile__c = 'a0E2400000iKaU2EAK';
        c.Value_Segment__c = 'VIP';
        c.Is_Managed__c = true;
        insert c;
        
         
        Contact c2= new Contact();
        c2.FirstName = 'A';
        c2.LastName = 'bc';
        c2.Brand_Name__c = nordicBet.Id;
        c2.Country__c = country.Id;
        c2.OwnerId = '00524000007TqeTAAS';
        c2.KAM_Profile__c = 'a0E2400000iKaU2EAK';
        c2.Value_Segment__c = 'VIP_Diamond';
        c2.Is_Managed__c = true;
        insert c2;
          
          
             
        Contact c3= new Contact();
        c3.FirstName = 'B';
        c3.LastName = 'Afdsafds';
        c3.Brand_Name__c = betsafe.Id;
        c3.Country__c = country.Id;
        c3.OwnerId = '00524000007TqeTAAS';
        c3.KAM_Profile__c = 'a0E2400000iKaU2EAK';
        c3.Value_Segment__c = 'VIP_KeyAccount';
        c3.Is_Managed__c = true;
        insert c3;
          
          
        KAMReplacementAssignments.ReplaceKAM(New ID[]{kp.Id});
        Test.stopTest();
        
        Contact con1 = [SELECT Owner_Unvailable__c, OwnerId FROM Contact WHERE Id = :c.Id];
        System.AssertEquals('00524000007TYghAAG', con1.OwnerId);
        System.AssertEquals(true, con1.Owner_Unvailable__c);
        
        Contact con2 = [SELECT Owner_Unvailable__c, OwnerId FROM Contact WHERE Id = :c2.Id];
        System.AssertEquals('00524000007TqeTAAS', con2.OwnerId);
        System.AssertEquals(false, con2.Owner_Unvailable__c);*/
    }
    
    @isTest
    public static void testReassignmentYesTasks() {
        
        Test.startTest();
        
        Brand__c nordicBet = new Brand__c();
        Brand__c betsafe = new Brand__c();
        Country__c country = new Country__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile__c KAMJason = new KAM_Profile__c(); 
        
        User jasonUser = createUser('jVel', 'Jason', 'Vella', 'jason.vella@imovo.com', 'MyCustomRole1', 'jason.vella.testclass@imovo.com.mt');
        System.runAs(jasonUser){
           KAMJason  = createKAMProfile(jasonUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,True,True);
        }
         
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            country = createCountry('Norway');
            betsafe = createBrand('betsafe');
            nordicBet = createBrand('NordicBet');
                
            KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
            KAMDylan.Parent_KAM_Profile__c = KAMJason.Id;
            update KAMDylan;
            
            KAM_Profile_Brand__c KAMDylanBrand = createKAMProfileBrand(KAMDylan, nordicBet);
            KAM_Profile_Brand__c KAMDylanBrand2 = createKAMProfileBrand(KAMDylan, betsafe);
            KAM_Profile_Country__c KAMDylanCountry2 = createKAMProfileCountry(KAMDylan, country);
            
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, betsafe,'VIP_KeyAccount',a);
            c.OwnerId = jasonUser.id;
            c.KAM_Profile__c = KAMJason.id;
            c.Is_Managed__c = True;
            update c;
            
            Task t = createTask(c, 'Open', jasonUser, 'Inactivity', Schema.SObjectType.Task.getRecordTypeInfosByName().get('VIP Standard Tasks').getRecordTypeId());
            
            KAMReplacementAssignments.ReplaceKAM(New ID[]{KAMDylan.Id});
            Test.stopTest();
            
            Contact con3= [SELECT Owner_Unvailable__c, OwnerId FROM Contact WHERE Id = :c.Id];
            System.AssertEquals(dylanUSer.id, con3.OwnerId);
            System.AssertEquals(true, con3.Owner_Unvailable__c);
            
            Task t2 = [SELECT Id, WhoId, OwnerId FROM Task WHERE Id = :t.Id];
            System.AssertEquals(dylanUser.id, t2.OwnerId);
            
        }
    	/*
        Test.startTest();
        Brand__c nordicBet = [SELECT Id FROM Brand__c WHERE Name = 'NordicBet'];
        Brand__c betsafe = [SELECT Id FROM Brand__c WHERE Name = 'Betsafe'];
        
        Country__c country = [SELECT Id FROM Country__c WHERE Name = 'Norway'];
		
		KAM_Profile__c kp = new KAM_Profile__c();
        kp.KAM__c = '00524000007TYghAAG';
        kp.Start_Date__c = Date.today();
        kp.Manage_VIP_Customers__c = true;
        kp.Manage_VIP_Key_Account_Customers__c = true;
        kp.RecordTypeId = '01224000000gTCNAA2';
        kp.Parent_KAM_Profile__c = 'a0E2400000iKaU2EAK';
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
        c3.OwnerId = '00524000007TqeTAAS';
        c3.KAM_Profile__c = 'a0E2400000iKaU2EAK';
        c3.Value_Segment__c = 'VIP_KeyAccount';
        c3.Is_Managed__c = true;
        insert c3;
              
        Task t1 = new Task();
        t1.WhoId = c3.Id;
        t1.Status = 'Open';
        t1.OwnerId = '00524000007TqeTAAS';
        t1.Category__c = 'Inactivity';
        t1.RecordTypeId = '01224000000gSMiAAM';
        insert t1;
          
        KAMReplacementAssignments.ReplaceKAM(New ID[]{kp.Id});
        Test.stopTest();
        
        Contact con3= [SELECT Owner_Unvailable__c, OwnerId FROM Contact WHERE Id = :c3.Id];
        System.AssertEquals('00524000007TYghAAG', con3.OwnerId);
        System.AssertEquals(true, con3.Owner_Unvailable__c);
        
        Task t2 = [SELECT Id, WhoId, OwnerId FROM Task WHERE Id = :t1.Id];
        System.AssertEquals('00524000007TYghAAG', t2.OwnerId);*/
    }
}