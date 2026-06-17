/**
 * @description       : 
 * @author            : Thiago Balancin
 * @group             : 
 * @last modified on  : 07-05-2021
 * @last modified by  : Thiago Balancin
 * Modifications Log 
 * Ver   Date         Author            Modification
 * 1.0   07-05-2021   Thiago Balancin   Initial Version
**/
@istest
public class TestKAMProfileUpdateAllExisting {
    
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
   
   @isTest
   public static void testUpdateAllNoSegments(){
       
       Test.startTest();
        
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            countryMalta = createCountry('Malta');
        	brandRaceBets = createBrand('Racebets');
            
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            KAMDylan.Update_All_Existing_Records__c=true;
            update KAMDylan;
            
            Boolean kpresult = [SELECT Update_All_Existing_Records__c FROM KAM_Profile__c WHERE Id = :KAMDylan.Id].Update_All_Existing_Records__c;
        	System.assertEquals(false, kpresult);  
            
        }
       
       Test.stopTest();
        
   }
    
    @isTest
    public static void testUpdateAllNoCountries(){
         
        Test.startTest();
        
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            countryMalta = createCountry('Malta');
        	brandRaceBets = createBrand('Racebets');
            
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            
            KAM_Profile_Country__c KAMDylanCountry = createKAMProfileCountry(KAMDylan, countryMalta);
            KAM_Profile_Brand__c KAMDylanBrand = createKAMProfileBrand(KAMDylan, brandRaceBets);
            
            KAMDylan.Update_All_Existing_Records__c=true;
            update KAMDylan;
            
            Boolean kpresult = [SELECT Update_All_Existing_Records__c FROM KAM_Profile__c WHERE Id = :KAMDylan.Id].Update_All_Existing_Records__c;
        	System.assertEquals(false, kpresult);     
        }
     }
     
     @isTest
     public static void testUpdateAllNoContacts(){
         
        Test.startTest();
         
        Brand__c brandBetsson = new Brand__c();
        Brand__c brandRacebets = new Brand__c();
        Country__c countryMalta = new Country__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();

        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            countryMalta = createCountry('Malta');
        	brandRaceBets = createBrand('Racebets');
            brandBetsson = createBrand('Betsson');
            
        	KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'VIP',a);
            c.OwnerId = KAMDylan.KAM__c;
            update c;
            
            KAM_Profile_Country__c KAMDylanCountry = createKAMProfileCountry(KAMDylan, countryMalta);
            KAM_Profile_Brand__c KAMDylanBrand = createKAMProfileBrand(KAMDylan, brandRaceBets);
            
            KAMDylan.Update_All_Existing_Records__c=true;
            update KAMDylan;
            
            Boolean kpresult = [SELECT Update_All_Existing_Records__c FROM KAM_Profile__c WHERE Id = :KAMDylan.Id].Update_All_Existing_Records__c;
        	System.assertEquals(false, kpresult);     
            
        } 
         
        Test.stopTest();
     }
     
    @isTest
     public static void testExistingContactsKAMIDTrue(){
         
        Test.startTest();
         
        Brand__c brandBetsson = new Brand__c();
        Brand__c brandRacebets = new Brand__c();
        Country__c countryMalta = new Country__c();
        Country__c countryGermany = new Country__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile__c KAMCCRM = new KAM_Profile__c();
         
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','ccrm.testclass@live.com');
        System.runAs(ccrm){
            KAMCCRM  = createKAMProfile(ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,True,True);
        }
        
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
                
            countryMalta = createCountry('Malta');
            countryGermany = createCountry('Germany');
            brandRaceBets = createBrand('Racebets');
            brandBetsson = createBrand('Betsson');
            
            KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,False,True,True);
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'VIP',a);
            c.KAM_Profile__c = KAMDylan.ID;
            c.OwnerId = dylanUser.ID;
            c.Brand_Name__c = brandBetsson.Id;
            c.Country__c = countryMalta.Id;
            c.MailingCountry = 'Malta';
            
            update c;
            
            Account a2 = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c2 = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandRaceBets,'VIP_KeyAccount',a2);
            c2.KAM_Profile__c = KAMDylan.ID;
            c2.OwnerId = dylanUser.ID;
            c2.Brand_Name__c = brandBetsson.Id;
            c2.Country__c = countryGermany.Id;
            c2.MailingCountry = 'Germany';
            
            update c2;
            
            KAM_Profile_Country__c KAMDylanCountry = createKAMProfileCountry(KAMDylan, countryMalta);
            KAM_Profile_Brand__c KAMDylanBrand = createKAMProfileBrand(KAMDylan, brandBetsson);
            
            KAMDylan.Update_All_Existing_Records__c = true;
            update KAMDylan;
            
            Contact cgetdata = [SELECT OwnerId, KAM_Profile__c,Brand_Name__c,Country__c FROM Contact WHERE Id = :c.Id];                              
            Contact c2getdata = [SELECT OwnerId, KAM_Profile__c FROM Contact WHERE Id = :c2.Id];
            
            System.AssertEquals(cgetdata.OwnerId , DylanUser.ID);
            System.AssertEquals(cgetdata.KAM_Profile__c, KAMDylan.Id);
            
            System.AssertEquals(c2getdata.OwnerId , DylanUser.ID);

            Boolean kpresult = [SELECT Update_All_Existing_Records__c FROM KAM_Profile__c WHERE Id = :KAMDylan.Id].Update_All_Existing_Records__c;
            System.assertEquals(false, kpresult);
            
            Test.stopTest();
            
            /*Brand__c brand = [SELECT Id FROM Brand__c WHERE Name = 'Betsson'];
            Country__c country = [SELECT Id FROM Country__c WHERE Name = 'United Kingdom'];
            Country__c country2 = [SELECT Id FROM Country__c WHERE Name = 'Germany'];
            
            KAM_Profile__c kp = new KAM_Profile__c();
            kp.KAM__c = '00524000007TYghAAG';
            kp.Start_Date__c = Date.today();
            kp.Manage_VIP_Customers__c = true;
            kp.Manage_VIP_Diamonds_Customers__c = true;
            kp.RecordTypeId = '01224000000gTCMAA2';
            insert kp;
            
            // contact c to remain assigned to kp
            Contact c= new Contact();
            c.FirstName = 'Madeleine';
            c.LastName = 'Test Markne';
            c.Brand_Name__c = brand.Id;
            c.Country__c = country.Id;
            c.MailingCountry = 'United Kingdom';
            c.OwnerId = '00524000007TYghAAG';
            c.KAM_Profile__c = kp.Id;
            c.Is_Managed__c = true; 
            c.Value_Segment__c = 'VIP';
            insert c;
            
            //contact c2 to reassign to CCRM & KP removed   
            Contact c2= new Contact();
            c2.FirstName = 'Madeleine';
            c2.LastName = 'Test Markne';
            c2.Brand_Name__c = brand.Id;
            c2.Country__c = country2.Id;
            c2.MailingCountry = 'Germany';
            c2.OwnerId = '00524000007TYghAAG';
            c2.KAM_Profile__c = kp.Id;
            c2.Is_Managed__c = true; 
            c2.Value_Segment__c = 'VIP_KeyAccount';
            insert c2;
            
            KAM_Profile_Brand__c kpb = new KAM_Profile_Brand__c();
            kpb.Brand__c = brand.Id;
            kpb.KAM_Profile__c = kp.Id;
            insert kpb;  
            
            KAM_Profile_Country__c kpc = new KAM_Profile_Country__c();
            kpc.Country__c = country.Id;
            kpc.KAM_Profile__c = kp.Id;
            insert kpc;
            
            kp.Update_All_Existing_Records__c = true;
            update kp;
            
            Contact cgetdata = [SELECT OwnerId, KAM_Profile__c FROM Contact WHERE Id = :c.Id];
            Contact c2getdata = [SELECT OwnerId, KAM_Profile__c FROM Contact WHERE Id = :c2.Id];
            
            System.AssertEquals(cgetdata.OwnerId , '00524000007TYghAAG');
            System.AssertEquals(cgetdata.KAM_Profile__c, kp.Id);
            
            System.AssertEquals(c2getdata.OwnerId , '00524000007TYghAAG');
            
            Boolean kpresult = [SELECT Update_All_Existing_Records__c FROM KAM_Profile__c WHERE Id = :kp.Id].Update_All_Existing_Records__c;
            System.assertEquals(false, kpresult); */
            
           }  
     }
    
    @isTest
    public static void testExistingContactsDifferentKAMID(){
        
       	Test.startTest();
         
        Brand__c brandBetsson = new Brand__c();
        Brand__c brandRacebets = new Brand__c();
        Country__c countryMalta = new Country__c();
        Country__c countryGermany = new Country__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile__c KAMCCRM = new KAM_Profile__c();
         
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','ccrm.testclass@live.com');
        System.runAs(ccrm){
            KAMCCRM  = createKAMProfile(ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,True,True);
        }
        
        User jasonUser = createUser('jVel', 'Jason', 'Vella', 'jason.vella@imovo.com', 'MyCustomRole3','jason.vella.testclass@imovo.com');
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
                
            countryMalta = createCountry('Malta');
            countryGermany = createCountry('Germany');
            brandBetsson = createBrand('Betsson');
            
            KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,False,True,True);
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandBetsson,'VIP',a);
            c.OwnerId = jasonUser.ID;
            c.Brand_Name__c = brandBetsson.Id;
            c.Country__c = countryMalta.Id;
            c.MailingCountry = 'Malta';
            c.Is_Managed__c = true;
            
            update c;
            
            Contact c2 = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),countryMalta, brandBetsson,'VIP_Diamond',a);
            c2.OwnerId = dylanUser.ID;
            c2.Brand_Name__c = brandBetsson.Id;
            c2.Country__c = countryMalta.Id;
            c2.MailingCountry = 'Malta';
            c2.Is_Managed__c = true;
            
            update c2;
            
            KAM_Profile_Country__c KAMDylanCountry = createKAMProfileCountry(KAMDylan, countryMalta);
            KAM_Profile_Brand__c KAMDylanBrand = createKAMProfileBrand(KAMDylan, brandBetsson);
            
            KAMDylan.Update_All_Existing_Records__c = true;
            update KAMDylan;
            
            Contact cgetdata = [SELECT OwnerId, KAM_Profile__c FROM Contact WHERE Id = :c.Id];
            Contact c2getdata = [SELECT OwnerId, KAM_Profile__c FROM Contact WHERE Id = :c2.Id];          	
            
            System.AssertEquals(cgetdata.OwnerId , jasonUser.ID);
        
            System.AssertEquals(c2getdata.OwnerId , '00524000007TcfYAAS');
            //System.AssertEquals(c2getdata.KAM_Profile__c, KAMCCRM.id);
            
            Boolean kpresult = [SELECT Update_All_Existing_Records__c FROM KAM_Profile__c WHERE Id = :KAMDylan.Id].Update_All_Existing_Records__c;
            System.assertEquals(false, kpresult);
        }
    }
        

        /*Brand__c brand = [SELECT Id FROM Brand__c WHERE Name = 'Betsson'];
        Country__c country = [SELECT Id FROM Country__c WHERE Name = 'United Kingdom'];
        
        KAM_Profile__c kp = new KAM_Profile__c();
        kp.KAM__c = '00524000007TYghAAG';
        kp.Start_Date__c = Date.today();
        kp.Manage_VIP_Customers__c = true;
        kp.Manage_VIP_Diamonds_Customers__c = true;
        kp.RecordTypeId = '01224000000gTCMAA2';
        
        insert kp;
        
        // contact c to remain assigned to kp
        Contact c= new Contact();
        c.FirstName = 'Madeleine';
        c.LastName = 'Test Markne';
        c.Brand_Name__c = brand.Id;
        c.Country__c = country.Id;
        c.MailingCountry = 'United Kingdom';
        c.OwnerId = '00524000006WJ4fAAG';
        c.Is_Managed__c = true;
        c.Value_Segment__c = 'VIP';
        insert c;
        
        //contact c2 to reassign to CCRM & KP removed   
        Contact c2= new Contact();
        c2.FirstName = 'Madeleine';
        c2.LastName = 'Test Markne';
        c2.Brand_Name__c = brand.Id;
        c2.Country__c = country.Id;
        c2.MailingCountry = 'United Kingdom';
        c2.OwnerId = '00524000007TYghAAG';
        c2.Is_Managed__c = true; 
        c2.Value_Segment__c = 'VIP_Diamond';
        insert c2;
        
        KAM_Profile_Brand__c kpb = new KAM_Profile_Brand__c();
        kpb.Brand__c = brand.Id;
        kpb.KAM_Profile__c = kp.Id;
        insert kpb;  
        
        KAM_Profile_Country__c kpc = new KAM_Profile_Country__c();
        kpc.Country__c = country.Id;
        kpc.KAM_Profile__c = kp.Id;
        insert kpc;
        
        kp.Update_All_Existing_Records__c = true;
        update kp;
        
        Contact cgetdata = [SELECT OwnerId, KAM_Profile__c FROM Contact WHERE Id = :c.Id];
        Contact c2getdata = [SELECT OwnerId, KAM_Profile__c FROM Contact WHERE Id = :c2.Id];
        
        System.AssertEquals(cgetdata.OwnerId , '00524000006WJ4fAAG');
        
        System.AssertEquals(c2getdata.OwnerId , '00524000007TcfYAAS');
        System.AssertEquals(c2getdata.KAM_Profile__c, 'a0E2400000iKy6nEAC');
        
        Boolean kpresult = [SELECT Update_All_Existing_Records__c FROM KAM_Profile__c WHERE Id = :kp.Id].Update_All_Existing_Records__c;
        System.assertEquals(false, kpresult);     */   
     
    @isTest
    public static void testAdditionalContactssameKPID(){
         
        Brand__c brand = new Brand__c();
        Brand__c betsafe = new Brand__c();
        Country__c country = new Country__c();
        Country__c country2 = new Country__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile__c KAMJason = new KAM_Profile__c();
        KAM_Profile__c KAMCCRM = new KAM_Profile__c();
         

         
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','ccrm.testclass@live.com');
        System.runAs(ccrm){
            KAMCCRM  = createKAMProfile(ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
        }
        
        User jasonUser = createUser('jVel', 'Jason', 'Vella', 'jason.vella@imovo.com', 'MyCustomRole3','jason.vella.testclass@imovo.com');
        System.runAs(jasonUser){
           KAMJason  = createKAMProfile(jasonUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,True,True);
        }
         
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            brand = createBrand('Betsson');
            betsafe = createBrand('Betsafe');
            country = createCountry('United Kingdom');
            country2 = createCountry('Germany');
                
            KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
            
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, betsafe,'VIP',a);
            c.OwnerId = dylanUser.ID;
            c.MailingCountry = 'United Kingdom';
            c.Is_Managed__c = true;
            c.KAM_Profile__c = KAMDylan.ID;
            c.customerGuid__c = '123456767';
            update c;
            
            Contact c2 = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, betsafe,'VIP',a);
            c2.OwnerId = jasonUser.ID;
            c2.MailingCountry = 'United Kingdom';
            c2.Is_Managed__c = true;
            c2.KAM_Profile__c = KAMJason.ID;
            c2.customerGuid__c = '4444444444444';
            update c2;
            
            KAM_Profile_Country__c KAMDylanCountry = createKAMProfileCountry(KAMDylan, country);
            KAM_Profile_Brand__c KAMDylanBrand = createKAMProfileBrand(KAMDylan, brand);
            
            KAM_Profile_Country__c KAMJasonCountry = createKAMProfileCountry(KAMJason, country2);
            KAM_Profile_Brand__c KAMJasonBrand = createKAMProfileBrand(KAMJason, brand);
            
            Excluded_Contacts__c add = new Excluded_Contacts__c();
            add.Name = '123456767';
            add.Excluded_From__c = KAMDylan.Id;
            add.Included_to__c = KAMJason.Id;
            add.KAM__c = jasonUser.ID;
            add.Active__c = true;
            add.Reason__c = 'Language';
            insert add;
            
            Excluded_Contacts__c exclkp2 = new Excluded_Contacts__c();
            exclkp2.Name = '4444444444444';
            exclkp2.Excluded_From__c = KAMJason.Id;
            exclkp2.Included_to__c = KAMDylan.Id;
            exclkp2.KAM__c = dylanUser.ID;
            exclkp2.Active__c = true;
            exclkp2.Reason__c = 'Language';
            insert exclkp2;
            
            KAMDylan.Update_All_Existing_Records__c = true;
            update KAMDylan;
            
            KAMJason.Update_All_Existing_Records__c = true;
            update KAMJason;
            
            Contact cgetdata = [SELECT OwnerId, KAM_Profile__c FROM Contact WHERE Id = :c.Id];
            Contact c2getdata = [SELECT OwnerId, KAM_Profile__c FROM Contact WHERE Id = :c2.Id];
            
            System.AssertEquals(cgetdata.OwnerId , jasonUser.ID);
            System.AssertEquals(cgetdata.KAM_Profile__c, KAMJason.Id);
            
            System.AssertEquals(c2getdata.OwnerId , dylanUser.ID);
            System.AssertEquals(c2getdata.KAM_Profile__c, KAMDylan.ID);
            
            Boolean kpresult = [SELECT Update_All_Existing_Records__c FROM KAM_Profile__c WHERE Id = :KAMDylan.Id].Update_All_Existing_Records__c;
            System.assertEquals(false, kpresult);    
            
        }
         
        /*Brand__c brand = [SELECT Id FROM Brand__c WHERE Name = 'Betsson'];
        Country__c country = [SELECT Id FROM Country__c WHERE Name = 'United Kingdom'];
        Brand__c betsafe = [SELECT Id FROM Brand__c WHERE Name = 'Betsafe'];
        Country__c country2 = [SELECT Id FROM Country__c WHERE Name = 'Germany'];
        
        KAM_Profile__c kp = new KAM_Profile__c();
        kp.KAM__c = '00524000007TYghAAG';
        kp.Start_Date__c = Date.today();
        kp.Manage_VIP_Customers__c = true;
        kp.Manage_VIP_Key_Account_Customers__c = true;
        kp.RecordTypeId = '01224000000gTCMAA2';
        insert kp;
        
        KAM_Profile__c kp2 = new KAM_Profile__c();
        kp2.KAM__c = '00524000006WJ4fAAG';
        kp2.Start_Date__c = Date.today();
        kp2.Manage_VIP_Diamonds_Customers__c = true;
        kp2.RecordTypeId = '01224000000gTCMAA2';
        insert kp2;
                    
        //contact c3 to remain assigned to KP1  
        Contact c3= new Contact();
        c3.FirstName = 'Madeleine';
        c3.LastName = 'Test Markne';
        c3.Brand_Name__c = betsafe.Id;
        c3.Country__c = country.Id;
        c3.MailingCountry = 'United Kingdom';
        c3.OwnerId = '00524000007TYghAAG';
        c3.KAM_Profile__c = kp.Id;
        c3.Is_Managed__c = true; 
        c3.Value_Segment__c = 'VIP';
        c3.customerGuid__c = '123456767';
        insert c3;
        
        //contact c4 to be excluded from KP2
        Contact c4= new Contact();
        c4.FirstName = 'Madeleine';
        c4.LastName = 'Test Markne';
        c4.Brand_Name__c = betsafe.Id;
        c4.Country__c = country.Id;
        c4.MailingCountry = 'United Kingdom';
        c4.OwnerId = '00524000006WJ4fAAG';
        c4.KAM_Profile__c = kp2.Id;
        c4.Is_Managed__c = true; 
        c4.Value_Segment__c = 'VIP';
        c4.customerGuid__c = '4444444444444';
        insert c4;
        
        
        KAM_Profile_Brand__c kpb = new KAM_Profile_Brand__c();
        kpb.Brand__c = brand.Id;
        kpb.KAM_Profile__c = kp.Id;
        insert kpb;  
        
        KAM_Profile_Country__c kpc = new KAM_Profile_Country__c();
        kpc.Country__c = country.Id;
        kpc.KAM_Profile__c = kp.Id;
        insert kpc;
        
        KAM_Profile_Brand__c kpb2 = new KAM_Profile_Brand__c();
        kpb2.Brand__c = brand.Id;
        kpb2.KAM_Profile__c = kp2.Id;
        insert kpb2;  
        
        KAM_Profile_Country__c kpc2 = new KAM_Profile_Country__c();
        kpc2.Country__c = country2.Id;
        kpc2.KAM_Profile__c = kp2.Id;
        insert kpc2;
        
        Excluded_Contacts__c add = new Excluded_Contacts__c();
        add.Name = '123456767';
        add.Excluded_From__c = kp.Id;
        add.Included_to__c = kp2.Id;
        add.KAM__c = '00524000006WJ4fAAG';
        add.Active__c = true;
        add.Reason__c = 'Language';
        insert add;
        
        Excluded_Contacts__c exclkp2 = new Excluded_Contacts__c();
        exclkp2.Name = '4444444444444';
        exclkp2.Excluded_From__c = kp2.Id;
        exclkp2.Included_to__c = kp.Id;
        exclkp2.KAM__c = '00524000007TYghAAG';
        exclkp2.Active__c = true;
        exclkp2.Reason__c = 'Language';
        insert exclkp2;
        
        kp.Update_All_Existing_Records__c = true;
        update kp;
        
        kp2.Update_All_Existing_Records__c = true;
        update kp2;
        
        Contact c3getdata = [SELECT OwnerId, KAM_Profile__c FROM Contact WHERE Id = :c3.Id];
        Contact c4getdata = [SELECT OwnerId, KAM_Profile__c FROM Contact WHERE Id = :c4.Id];
        
        System.AssertEquals(c3getdata.OwnerId , '00524000006WJ4fAAG');
        System.AssertEquals(c3getdata.KAM_Profile__c, kp2.Id);
        
        System.AssertEquals(c4getdata.OwnerId , '00524000007TYghAAG');
        System.AssertEquals(c4getdata.KAM_Profile__c, kp.Id);
        
        Boolean kpresult = [SELECT Update_All_Existing_Records__c FROM KAM_Profile__c WHERE Id = :kp.Id].Update_All_Existing_Records__c;
        System.assertEquals(false, kpresult);*/    
        
     }
     
     @isTest
     public static void testAdditionalContactsnoKPID(){
         
        Brand__c brand = new Brand__c();
        Brand__c betsafe = new Brand__c();
        Brand__c nordicBet = new Brand__c();
        Country__c country = new Country__c();
        Country__c country2 = new Country__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        KAM_Profile__c KAMJason = new KAM_Profile__c();
        KAM_Profile__c KAMCCRM = new KAM_Profile__c();
         
        User ccrm = createUser('ccrm','Central CRM','API','test@live.com','MyCustomRole1','ccrm.testclass@live.com');
        System.runAs(ccrm){
            KAMCCRM  = createKAMProfile(ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
        }
        
        User jasonUser = createUser('jVel', 'Jason', 'Vella', 'jason.vella@imovo.com', 'MyCustomRole3','jason.vella.testclass@imovo.com');
        System.runAs(jasonUser){
           KAMJason  = createKAMProfile(jasonUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,True,True);
        }
         
        User dylanUser = createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            brand = createBrand('Betsson');
            betsafe = createBrand('Betsafe');
            nordicBet = createBrand('NordicBet');
            country = createCountry('United Kingdom');
            country2 = createCountry('Germany');
                
            KAMDylan  = createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
            
            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            //Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, betsafe,'VIP',a);
            Contact c = new Contact();
            c.LastName = 'Agius';
            c.RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
            c.Country__c = country.ID;
            c.Brand_Name__c = betsafe.ID;
            c.Value_Segment__c = 'VIP';
            c.AccountID = a.id;
            c.OwnerId = ccrm.ID;
            c.MailingCountry = 'United Kingdom';
            c.Is_Managed__c = true;
            c.KAM_Profile__c = KAMDylan.ID;
            c.customerGuid__c = '123456767';
            insert c;
            
            //Contact c2 = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, betsafe,'VIP_KeyAccount',a);
            Contact c2 = new Contact();
            c2.LastName = 'Agius';
            c2.RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
            c2.Country__c = country.ID;
            c2.Brand_Name__c = betsafe.ID;
            c2.Value_Segment__c = 'VIP_KeyAccount';
            c2.AccountID = a.id;
            c2.OwnerId = ccrm.ID;
            c2.MailingCountry = 'United Kingdom';
            c2.Is_Managed__c = true;
            c2.KAM_Profile__c = KAMDylan.ID;
            c2.customerGuid__c = '4444444444444';
            insert c2;
            
            //Contact c3 = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, nordicBet,'VIP_KeyAccount',a);
            Contact c3 = new Contact();
            c3.LastName = 'Agius';
            c3.RecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId();
            c3.Country__c = country.ID;
            c3.Brand_Name__c = nordicBet.ID;
            c3.Value_Segment__c = 'VIP_KeyAccount';
            c3.AccountID = a.id;
            c3.OwnerId = ccrm.ID;
            c3.MailingCountry = 'United Kingdom';
            c3.Is_Managed__c = true;
            c3.KAM_Profile__c = KAMDylan.ID;
            c3.customerGuid__c = '4jfuo643kf';
            insert c3;
            
            KAM_Profile_Country__c KAMDylanCountry = createKAMProfileCountry(KAMDylan, country);
            KAM_Profile_Brand__c KAMDylanBrand = createKAMProfileBrand(KAMDylan, brand);
            
            KAM_Profile_Country__c KAMJasonCountry = createKAMProfileCountry(KAMJason, country2);
            KAM_Profile_Brand__c KAMJasonBrand = createKAMProfileBrand(KAMJason, brand);
            
            Excluded_Contacts__c add = new Excluded_Contacts__c();
            add.Name = '123456767';
            add.Excluded_From__c = KAMDylan.Id;
            add.Included_to__c = KAMJason.Id;
            add.KAM__c = jasonUser.ID;
            add.Active__c = true;
            add.Reason__c = 'Language';
            insert add;
            
            Excluded_Contacts__c add2 = new Excluded_Contacts__c();
            add2.Name = '4jfuo643kf';
            add2.Excluded_From__c = KAMDylan.Id;
            add2.Included_to__c = KAMJason.Id;
            add2.KAM__c = jasonUser.ID;
            add2.Active__c = true;
            add2.Reason__c = 'Language';
            insert add2;
            
            Excluded_Contacts__c exclkp2 = new Excluded_Contacts__c();
            exclkp2.Name = '4444444444444';
            exclkp2.Excluded_From__c = KAMJason.Id;
            exclkp2.Included_to__c = KAMDylan.Id;
            exclkp2.KAM__c = dylanUser.ID;
            exclkp2.Active__c = true;
            exclkp2.Reason__c = 'Language';
            insert exclkp2;
            
            KAMDylan.Update_All_Existing_Records__c = true;
            update KAMDylan;
            
            KAMJason.Update_All_Existing_Records__c = true;
            update KAMJason;
            
            List<String> contactsIDs = new List<String>{c.ID, c2.id, c3.id};
            
           /* List<Contact> conts = [SELECT OwnerId, KAM_Profile__c FROM Contact WHERE Id IN :contactsIDs];
            
            for(Contact cont : conts){
                
                if(cont.ID == c.ID){
                    System.AssertEquals(cont.OwnerId , jasonUser.ID);
            		System.AssertEquals(cont.KAM_Profile__c, KAMJason.Id);
                }else if(cont.ID == c2.ID){
                    System.AssertEquals(cont.OwnerId , dylanUser.ID);
            		System.AssertEquals(cont.KAM_Profile__c, KAMdylan.Id);
                }else if(cont.ID == c3.ID){
                    System.AssertEquals(cont.OwnerId , jasonUser.ID);
            		System.AssertEquals(cont.KAM_Profile__c, KAMJason.Id);
                }
            }
            
            Boolean kpresult = [SELECT Update_All_Existing_Records__c FROM KAM_Profile__c WHERE Id = :KAMDylan.Id].Update_All_Existing_Records__c;
            System.assertEquals(false, kpresult);    */
            
        }
         
        /*Brand__c brand = [SELECT Id FROM Brand__c WHERE Name = 'Betsson'];
        Country__c country = [SELECT Id FROM Country__c WHERE Name = 'United Kingdom'];
        Brand__c betsafe = [SELECT Id FROM Brand__c WHERE Name = 'Betsafe'];
        Brand__c nordicBet = [SELECT Id FROM Brand__c WHERE Name = 'NordicBet'];
        Country__c country2 = [SELECT Id FROM Country__c WHERE Name = 'Germany'];

        KAM_Profile__c kp = new KAM_Profile__c();
        kp.KAM__c = '00524000007TYghAAG';
        kp.Start_Date__c = Date.today();
        kp.Manage_VIP_Customers__c = true;
        kp.Manage_VIP_Key_Account_Customers__c = true;
        kp.RecordTypeId = '01224000000gTCMAA2';
        insert kp;
        
        KAM_Profile__c kp2 = new KAM_Profile__c();
        kp2.KAM__c = '00524000006WJ4fAAG';
        kp2.Start_Date__c = Date.today();
        kp2.Manage_VIP_Diamonds_Customers__c = true;
        kp2.RecordTypeId = '01224000000gTCMAA2';
        insert kp2;
                    
        Contact c3= new Contact();
        c3.FirstName = 'Madeleine';
        c3.LastName = 'Test Markne';
        c3.Brand_Name__c = betsafe.Id;
        c3.Country__c = country.Id;
        c3.MailingCountry = 'United Kingdom';
        c3.OwnerId = '00524000007TcfYAAS';
        c3.Is_Managed__c = true; 
        c3.Value_Segment__c = 'VIP';
        c3.customerGuid__c = '123456767';
        c3.KAM_Profile__c = kp.Id;
        insert c3;
        
        Contact c4= new Contact();
        c4.FirstName = 'Madeleine';
        c4.LastName = 'Test Markne';
        c4.Brand_Name__c = betsafe.Id;
        c4.Country__c = country.Id;
        c4.MailingCountry = 'United Kingdom';
        c4.OwnerId = '00524000007TcfYAAS';
        c4.Is_Managed__c = true; 
        c4.Value_Segment__c = 'VIP_KeyAccount';
        c4.customerGuid__c = '4444444444444';
        insert c4;
        
        Contact c5= new Contact();
        c5.FirstName = 'Madeleine';
        c5.LastName = 'Test Markne';
        c5.Brand_Name__c = nordicBet.Id;
        c5.Country__c = country.Id;
        c5.MailingCountry = 'United Kingdom';
        c5.OwnerId = '00524000007TcfYAAS';
        c5.Is_Managed__c = true; 
        c5.KAM_Profile__c = kp.Id;
        c5.Value_Segment__c = 'VIP_KeyAccount';
        c5.customerGuid__c = '4jfuo643kf';
        insert c5;
 
        KAM_Profile_Brand__c kpb = new KAM_Profile_Brand__c();
        kpb.Brand__c = brand.Id;
        kpb.KAM_Profile__c = kp.Id;
        insert kpb;  
        
        KAM_Profile_Country__c kpc = new KAM_Profile_Country__c();
        kpc.Country__c = country.Id;
        kpc.KAM_Profile__c = kp.Id;
        insert kpc;
        
        KAM_Profile_Brand__c kpb2 = new KAM_Profile_Brand__c();
        kpb2.Brand__c = brand.Id;
        kpb2.KAM_Profile__c = kp2.Id;
        insert kpb2;  
        
        KAM_Profile_Country__c kpc2 = new KAM_Profile_Country__c();
        kpc2.Country__c = country2.Id;
        kpc2.KAM_Profile__c = kp2.Id;
        insert kpc2;
        
        Excluded_Contacts__c add = new Excluded_Contacts__c();
        add.Name = '123456767';
        add.Excluded_From__c = kp.Id;
        add.Included_to__c = kp2.Id;
        add.KAM__c = '00524000006WJ4fAAG';
        add.Active__c = true;
        add.Reason__c = 'Language';
        insert add;
        
        Excluded_Contacts__c add2 = new Excluded_Contacts__c();
        add2.Name = '4jfuo643kf';
        add2.Excluded_From__c = kp.Id;
        add2.Included_to__c = kp2.Id;
        add2.KAM__c = '00524000006WJ4fAAG';
        add2.Active__c = true;
        add2.Reason__c = 'Language';
        insert add2;
        
        Excluded_Contacts__c exclkp2 = new Excluded_Contacts__c();
        exclkp2.Name = '4444444444444';
        exclkp2.Excluded_From__c = kp2.Id;
        exclkp2.Included_to__c = kp.Id;
        exclkp2.KAM__c = '00524000007TYghAAG';
        exclkp2.Active__c = true;
        exclkp2.Reason__c = 'Language';
        insert exclkp2;
        
        kp.Update_All_Existing_Records__c = true;
        update kp;
        
        kp2.Update_All_Existing_Records__c = true;
        update kp2;
        
        Contact c3getdata = [SELECT OwnerId, KAM_Profile__c FROM Contact WHERE Id = :c3.Id];
        Contact c4getdata = [SELECT OwnerId, KAM_Profile__c FROM Contact WHERE Id = :c4.Id];
        Contact c5getdata = [SELECT OwnerId, KAM_Profile__c FROM Contact WHERE Id = :c5.Id];
        
        System.AssertEquals(c3getdata.OwnerId , '00524000006WJ4fAAG');
        System.AssertEquals(c3getdata.KAM_Profile__c, kp2.Id);
        
        System.AssertEquals(c4getdata.OwnerId , '00524000007TYghAAG');
        System.AssertEquals(c4getdata.KAM_Profile__c, kp.Id);
        
        System.AssertEquals(c5getdata.OwnerId , '00524000006WJ4fAAG');
        System.AssertEquals(c5getdata.KAM_Profile__c, kp2.Id);
        
        Boolean kpresult = [SELECT Update_All_Existing_Records__c FROM KAM_Profile__c WHERE Id = :kp.Id].Update_All_Existing_Records__c;
        System.assertEquals(false, kpresult);  */     

     }
}