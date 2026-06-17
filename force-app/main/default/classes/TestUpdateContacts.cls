/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class TestUpdateContacts {
    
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
    
    public static Profile_Exclusion_Rules__c createProfileExclusionRules(Country__c Country, Brand__c Brand, Boolean ExcludeVIPCustomers, Boolean ExcludeVIPKeyAccountCustomer, Boolean ExcludeVIPDiamondsCustomers){
       	
        Profile_Exclusion_Rules__c excl = new Profile_Exclusion_Rules__c(Exclude_VIP_Customers__c = ExcludeVIPCustomers ,Exclude_VIP_Key_Account_Customers__c = ExcludeVIPKeyAccountCustomer, Exclude_VIP_Diamond_Customers__c = ExcludeVIPDiamondsCustomers, Country__c= country.ID, Brand__c = brand.ID);
        insert excl;
        return excl;
    }
    
    public static KAM_Profile_Profile_Exclusion_Rules__c createProfileExclusionRule(ID KAMID,Boolean active,Profile_Exclusion_Rules__c excl,Country__c Country, Brand__c Brand){

        KAM_Profile_Profile_Exclusion_Rules__c KAMExcl = new KAM_Profile_Profile_Exclusion_Rules__c(KAM_Profile__c = KAMID, Profile_Exclusion_Rules__c = excl.ID, Brand_Name__c = Brand.ID, Country_Name__c = Country.ID, active__c = True);
        
        insert KAMExcl;
        return KAMExcl;
    }

    @isTest
    static void testcontactUpdate() {
       
		Test.startTest();
        Brand__c nordicBet = new Brand__c();
        Brand__c betsafe = new Brand__c();
        Country__c country = new Country__c();
        KAM_Profile__c kp = new KAM_Profile__c ();
        KAM_Profile__c kp2 = new KAM_Profile__c ();
        KAM_Profile__c kpTest = new KAM_Profile__c ();
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        User jasonUser = createUser('jVel', 'Jason','Vella','jason.vella@imovo.com.mt','MyCustomRole1','jason.vella.testclass@betssongroup.com');
        User testUser = createUser('tTes', 'Tester','testClass','test.class@betssongroup.com','MyCustomRole3','test.testing.testclass@betssongroup.com');
        
        System.runAs(testUser){
            kpTest  = createKAMProfile(testUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,True,True);
        }
        
        System.runAs(dylanUser){
            
            nordicBet = createBrand('NordicBet');
        	betsafe = createBrand('Betsafe');
        	country = createCountry('Peru');
            
            kp  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
            KAM_Profile_Country__c kpc = createKAMProfileCountry(kp, country);
            KAM_Profile_Brand__c kpb = createKAMProfileBrand(kp, betsafe);
            KAM_Profile_Brand__c kpb2 = createKAMProfileBrand(kp, nordicBet);
        }
        
        System.runAs(jasonUser){
            
            kp2  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            KAM_Profile_Country__c kp2c2 = createKAMProfileCountry(kp2, country);
            KAM_Profile_Brand__c kp2b = createKAMProfileBrand(kp2, betsafe);
            KAM_Profile_Brand__c kp2b2 = createKAMProfileBrand(kp2, nordicBet);
            
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, betsafe,'VIP',a);
            c.KAM_Profile__c = kp.ID;
            c.Is_Managed__c = true;
            c.customerGuid__c = 'daa7c818-bdd9-4d7d-82ab-75108c63cfd9';
            c.OwnerId = dylanUser.id;
            
            update c;
            
            Contact c2 = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, betsafe,'VIP_KeyAccount',a);
            c2.KAM_Profile__c = kp.ID;
            c2.Is_Managed__c = true;
            c2.customerGuid__c = '4709111c-badd-46ab-bcf2-1f92b5d3b8a1';
            c2.OwnerId = dylanUser.id;
            
            update c2;
            
            Contact c3 = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, betsafe,'VIP_Diamond',a);
            c3.KAM_Profile__c = kp.ID;
            c3.Is_Managed__c = true;
            c3.customerGuid__c = '510b8333-42ec-4560-9d2b-99559a155c5b';
            c3.OwnerId = dylanUser.id;
            
            update c3;
            
            Contact c4 = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, betsafe,'VIP_KeyAccount',a);
            c4.KAM_Profile__c = kp.ID;
            c4.Is_Managed__c = true;
            c4.customerGuid__c = '10a196ce-24d3-451e-86c8-e4d54581d782'; 
            c4.OwnerId = dylanUser.id;
            
            update c4;
            
            Excluded_Contacts__c ex = new Excluded_Contacts__c();
            ex.Name = '10a196ce-24d3-451e-86c8-e4d54581d782';
            ex.Included_to__c = kpTest.ID;
            ex.KAM__c = testUser.ID;
            ex.Active__c = true;
            ex.Reason__c = 'Language';
            ex.Value_Segment__c = 'VIP_KeyAccount';
            ex.Excluded_From__c = kp.Id;
            ex.Brand__c = betsafe.Id;
            ex.Country__c = country.Id;
            insert ex;
            
            Contact_Transfer__c ce = new Contact_Transfer__c();
            ce.Brand__c = betsafe.Id;
            ce.Country__c = country.Id;
            ce.PVIP__c = false;
            ce.VIP_Diamond__c = false;
            ce.Segment_VIP__c = true;
            ce.VIP_Key_Account__c = true;
            ce.To_KAM__c = jasonUser.ID;
            ce.To_KAM_Profile__c = kp2.Id;
            ce.From_KAM_Profile__c = kp.Id;
            insert ce;
            
            UpdateContacts.UpdateContacts(New ID[]{ce.Id});
            
            Test.stopTest();
         
         	Contact con1 = [Select KAM_Profile__c,OwnerId FROM Contact WHERE Id = :c.Id];
         	//System.AssertEquals(con1.KAM_Profile__c, kp2.Id);
         	System.AssertEquals(con1.OwnerId, jasonUser.ID);
        }
        
        
        
        
      	/*Brand__c nordicBet = [SELECT Id FROM Brand__c WHERE Name = 'NordicBet'];
        Brand__c betsafe = [SELECT Id FROM Brand__c WHERE Name = 'Betsafe'];
        
        Country__c country = new Country__c();
        country.Name = 'Peru';
        insert country;*/
        
		//1
		/*
		KAM_Profile__c kp = new KAM_Profile__c ();
		kp.KAM__c = '00524000007TYghAAG';
        kp.Start_Date__c = Date.today();
        kp.Manage_VIP_Customers__c = true;
        kp.Manage_VIP_Key_Account_Customers__c = true;
        kp.RecordTypeId = '01224000000gTCMAA2';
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
       
       //2
        KAM_Profile__c kp2 = new KAM_Profile__c ();
		kp2.KAM__c = '00524000006WJ4fAAG';
        kp2.Start_Date__c = Date.today();
        kp2.RecordTypeId = '01224000000gTCMAA2';
        insert kp2;
       
        Contact c= new Contact();
        c.FirstName = 'Test';
        c.LastName = 'ABC';
        c.Brand_Name__c = betsafe.Id;
        c.Country__c = country.Id;
        c.OwnerId = '00524000007TYghAAG';
        c.KAM_Profile__c =kp.Id;
        c.Value_Segment__c = 'VIP';
        c.Is_Managed__c = true;
        c.customerGuid__c = 'daa7c818-bdd9-4d7d-82ab-75108c63cfd9';
        insert c;
       
        Contact c2= new Contact();
        c2.FirstName = 'Test';
        c2.LastName = 'def';
        c2.Brand_Name__c = betsafe.Id;
        c2.Country__c = country.Id;
        c2.OwnerId = '00524000007TYghAAG';
        c2.KAM_Profile__c = kp.Id;
        c2.Value_Segment__c = 'VIP_KeyAccount';
        c2.Is_Managed__c = true;
        c2.customerGuid__c = '4709111c-badd-46ab-bcf2-1f92b5d3b8a1';
        insert c2;
                 
        Contact c3= new Contact();
        c3.FirstName = 'Test';
        c3.LastName = 'ghi';
        c3.Brand_Name__c = betsafe.Id;
        c3.Country__c = country.Id;
        c3.OwnerId = '00524000007TYghAAG';
        c3.KAM_Profile__c = kp.Id;
        c3.Value_Segment__c = 'VIP_Diamond';
        c3.Is_Managed__c = true;
        c3.customerGuid__c = '510b8333-42ec-4560-9d2b-99559a155c5b'; 
        insert c3; 
        
        Contact c4= new Contact();
        c4.FirstName = 'Test';
        c4.LastName = 'ghi';
        c4.Brand_Name__c = betsafe.Id;
        c4.Country__c = country.Id;
        c4.OwnerId = '00524000007TYghAAG';
        c4.KAM_Profile__c = kp.Id;
        c4.Value_Segment__c = 'VIP_KeyAccount';
        c4.Is_Managed__c = true;
        c4.customerGuid__c = '10a196ce-24d3-451e-86c8-e4d54581d782'; 
        insert c4;     
        
        Excluded_Contacts__c ex = new Excluded_Contacts__c();
        ex.Name = '10a196ce-24d3-451e-86c8-e4d54581d782';
        ex.Included_to__c = 'a0E2400000iKaTwEAK';
        ex.KAM__c = '00524000007TamSAAS';
        ex.Active__c = true;
        ex.Reason__c = 'Language';
        ex.Value_Segment__c = 'VIP_KeyAccount';
        ex.Excluded_From__c = kp.Id;
        ex.Brand__c = betsafe.Id;
        ex.Country__c = country.Id;
        insert ex;
        
         Contact_Transfer__c ce = new Contact_Transfer__c();
         ce.Brand__c = betsafe.Id;
         ce.Country__c = country.Id;
         ce.PVIP__c = false;
         ce.VIP_Diamond__c = false;
         ce.Segment_VIP__c = true;
         ce.VIP_Key_Account__c = true;
         ce.To_KAM__c = '00524000006WJ4fAAG';
         ce.To_KAM_Profile__c = kp2.Id;
         ce.From_KAM_Profile__c = kp.Id;
         insert ce;
         
         UpdateContacts.UpdateContacts(New ID[]{ce.Id});
         
         Test.stopTest();
         
         Contact con1 = [Select KAM_Profile__c,OwnerId FROM Contact WHERE Id = :c.Id];
         System.AssertEquals(con1.KAM_Profile__c, kp2.Id);
         System.AssertEquals(con1.OwnerId, '00524000006WJ4fAAG');*/

       
    }
}