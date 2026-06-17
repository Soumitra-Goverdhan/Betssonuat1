/* 
About
------
Description: test class that covers the scenarios in Betsson_Contact_Assignment_SVC
Created Date: Jan 2023

History
-------
Created : Jan 2023 Jyothirmai M

*/
@isTest
public class Betsson_Contact_Assignment_SVC_TEST {
    
    @isTest
    public static void test_verifyPreferedProfileAssignments(){
        
        Test.startTest();
        
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        Brand__c brandBetsson = new Brand__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        Betsson_TEST_Utilities.customSettings_CentralCRM();
        Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
        User t_ccrm = new User(Id=ccrm_settings.UserID__c);
        Contact c1 = new Contact();
        Contact c2 = new Contact();
        User dylanUser = Betsson_TEST_Utilities.createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            
            countryMalta = Betsson_TEST_Utilities.createCountry('Peru','PE');
            brandRaceBets = Betsson_TEST_Utilities.createBrand('Betsson',null);
            
            KAMDylan  = Betsson_TEST_Utilities.createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,False,true,True);
            KAM_Profile_Country__c KAMDylanCountry = Betsson_TEST_Utilities.createKAMProfileCountry(KAMDylan, countryMalta);
            KAM_Profile_Brand__c KAMDylanBrand = Betsson_TEST_Utilities.createKAMProfileBrand(KAMDylan, brandRaceBets);
            Brand_Market_Assignment__c bmaDylan = Betsson_TEST_Utilities.createBrandMarketAssignment(KAMDylan.ID, countryMalta, brandRaceBets);
            
        }
        System.runAs(t_ccrm){
            KAM_Profile__c KAMt_ccrm  = Betsson_TEST_Utilities.createKAMProfile(t_ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            System.debug('t_ccrm ID: '+t_ccrm.Id);
            Account a = Betsson_TEST_Utilities.createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            c1 = Betsson_TEST_Utilities.createContact('Test1',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId(),countryMalta, brandRaceBets,'VIP_DIAMOND','VIP_DIAMOND',a);
            c2 = Betsson_TEST_Utilities.createContact('Test2',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId(),countryMalta, brandRaceBets,'VIP_DIAMOND','VIP_DIAMOND',a);
            List<Contact> list1 = BetssonPVIPController.getToDoContactList(t_ccrm.id);
            List<Contact> list2 = BetssonPVIPController.getDoneContactList(t_ccrm.id);   
            c1.Previous_KAM__c =dylanUser.Id;
            update c1;
            
        }
        
        System.runAs(t_ccrm){
            c1.Monthly_Segment__c ='VIP_KEYACCOUNT';
            update c1;
        }
        KAM_Profile__c KAMJohn = new KAM_Profile__c();
        User johnUser = Betsson_TEST_Utilities.createUser('jdoe', 'John','Doe','john.doe@betssongroup.com','MyCustomRole3','john.doe.testclass@betssongroup.com');
        System.runAs(johnUser){ 
            KAMJohn  = Betsson_TEST_Utilities.createKAMProfile(johnUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,True,true,True);
            KAM_Profile_Country__c KAMJohnCountry = Betsson_TEST_Utilities.createKAMProfileCountry(KAMJohn, countryMalta);
            KAM_Profile_Brand__c KAMJohnBrand = Betsson_TEST_Utilities.createKAMProfileBrand(KAMJohn, brandRaceBets);
            Brand_Market_Assignment__c bmaJohn = Betsson_TEST_Utilities.createBrandMarketAssignment(KAMJohn.ID, countryMalta, brandRaceBets);
            
        } 
        
        Test.stopTest();
    }
    @isTest
    public static void test_assignProfileOnOwnerChange(){
        
        Test.startTest();
        
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c();
        Brand__c brandBetsson = new Brand__c();
        
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        
        User adminuser = Betsson_TEST_Utilities.createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(adminuser){
            
            countryMalta = Betsson_TEST_Utilities.createCountry('Peru','PE');
            brandRaceBets = Betsson_TEST_Utilities.createBrand('Betsson',null);
            
            KAMDylan  = Betsson_TEST_Utilities.createKAMProfile(adminuser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,False,true,True);
            KAM_Profile_Country__c KAMDylanCountry = Betsson_TEST_Utilities.createKAMProfileCountry(KAMDylan, countryMalta);
            KAM_Profile_Brand__c KAMDylanBrand = Betsson_TEST_Utilities.createKAMProfileBrand(KAMDylan, brandRaceBets);
            Brand_Market_Assignment__c bmaDylan = Betsson_TEST_Utilities.createBrandMarketAssignment(KAMDylan.ID, countryMalta, brandRaceBets);
            
            
        }
        
        Betsson_TEST_Utilities.customSettings_CentralCRM();
        Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
        User t_ccrm = new User(Id=ccrm_settings.UserID__c);
        Contact c1 = new Contact();
        Contact c2 = new Contact();
        
        System.runAs(t_ccrm){
            KAM_Profile__c KAMt_ccrm  = Betsson_TEST_Utilities.createKAMProfile(t_ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            System.debug('t_ccrm ID: '+t_ccrm.Id);
            Account a = Betsson_TEST_Utilities.createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            c1 =Betsson_TEST_Utilities.createContact('Test1',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId(),countryMalta, brandRaceBets,'VIP_DIAMOND','VIP_DIAMOND',a);
            c2 = Betsson_TEST_Utilities.createContact('Test2',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId(),countryMalta, brandRaceBets,'VIP_DIAMOND','VIP_DIAMOND',a);
            List<Contact> list1 = BetssonPVIPController.getToDoContactList(t_ccrm.id);
            List<Contact> list2 = BetssonPVIPController.getDoneContactList(t_ccrm.id);    
            c1.OwnerId =adminuser.Id;  

            update c1;
            
        }
        
        Test.stopTest();
    }
     @isTest
    public static void test_assignUserRecordType(){
        
        Test.startTest();
        
        Country__c countryMalta = new Country__c();
        Brand__c brandRaceBets = new Brand__c(); 
        User adminuser = Betsson_TEST_Utilities.createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(adminuser){
            
            countryMalta = Betsson_TEST_Utilities.createCountry('Peru','PE');
            brandRaceBets = Betsson_TEST_Utilities.createBrand('Betsson','TECHSSON');
        }
        
        Betsson_TEST_Utilities.customSettings_CentralCRM();
        Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
        User t_ccrm = new User(Id=ccrm_settings.UserID__c);
        Contact c1 = new Contact();
        System.runAs(t_ccrm){
            KAM_Profile__c KAMt_ccrm  = Betsson_TEST_Utilities.createKAMProfile(t_ccrm, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),False,False,False,True);
            System.debug('t_ccrm ID: '+t_ccrm.Id);
            Account a = Betsson_TEST_Utilities.createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            c1 =Betsson_TEST_Utilities.createContact('Test1',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId(),countryMalta, brandRaceBets,'VIP_DIAMOND','VIP_DIAMOND',a);
            List<Contact> list1 = new List<Contact>();
            list1.add(c1);
            Betsson_Contact_Assignment_SVC.assignUserAccountRecordType(list1);
            
        }
        
        Test.stopTest();
    }
    
    
    @isTest
    public static void test_AssignToSystemUsers_CCRM(){
        
        Test.startTest();
        
        Country__c country = new Country__c();
        Brand__c brand = new Brand__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        
        User dylanUser = Betsson_TEST_Utilities.createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            country = Betsson_TEST_Utilities.createCountry('Malta','MT');
            brand = Betsson_TEST_Utilities.createBrand('Racebets', null);
            
            KAMDylan  = Betsson_TEST_Utilities.createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,True,True);
            KAM_Profile_Country__c KAMDylanCountry = Betsson_TEST_Utilities.createKAMProfileCountry(KAMDylan, country);
            KAM_Profile_Brand__c KAMDylanBrand = Betsson_TEST_Utilities.createKAMProfileBrand(KAMDylan, brand);
            Brand_Market_Assignment__c bmaDylan = Betsson_TEST_Utilities.createBrandMarketAssignment(KAMDylan.ID, country, brand);
        }
        
        Betsson_TEST_Utilities.customSettings_CentralCRM();
        Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
        User t_ccrm = new User(Id=ccrm_settings.UserID__c);
        Contact c = new Contact();
        
        System.runAs(t_ccrm){
            Account a = Betsson_TEST_Utilities.createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            c = Betsson_TEST_Utilities.createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, brand,'VIP_Diamond','VIP_Diamond',a);
            
            c.Value_Segment__c='NONE';
            c.Monthly_Segment__c='NONE';
            
            Update c;
        }
        
        Contact cont = [SELECT Hidden_Contact__c,KAM_Removal_TimeStamp__c,Brand_Name__c,KAM_Profile__c,ownerID From Contact WHERE ID =: c.ID];
        Betsson_Contact_Assignment_SVC.assignContactsToSystemUsers(new List<Contact>{cont} , true);
        
        Test.stopTest();
    }
    @isTest
    public static void test_AssignToSystemUsers_Zecure(){
        
        Test.startTest();
        
        Country__c country = new Country__c();
        Brand__c brand = new Brand__c();
        KAM_Profile__c KAMDylan = new KAM_Profile__c();
        
        User dylanUser = Betsson_TEST_Utilities.createUser('Dagi', 'Dylan','Agius','dylan.agius@betssongroup.com','MyCustomRole2','dylan.agius.testclass@betssongroup.com');
        System.runAs(dylanUser){
            country = Betsson_TEST_Utilities.createCountry('Malta','MT');
            brand = Betsson_TEST_Utilities.createBrand('Thrills','Zecure');
            
            KAMDylan  = Betsson_TEST_Utilities.createKAMProfile(dylanUser, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,True,True);
            KAM_Profile_Country__c KAMDylanCountry = Betsson_TEST_Utilities.createKAMProfileCountry(KAMDylan, country);
            KAM_Profile_Brand__c KAMDylanBrand = Betsson_TEST_Utilities.createKAMProfileBrand(KAMDylan, brand); 
            Brand_Market_Assignment__c bmaDylan = Betsson_TEST_Utilities.createBrandMarketAssignment(KAMDylan.ID, country, brand);
        }
        
        Betsson_TEST_Utilities.customSettings_CentralCRM();
        Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
        User t_ccrm = new User(Id=ccrm_settings.UserID__c);
        Contact c = new Contact();
        
        System.runAs(t_ccrm){
            Account a = Betsson_TEST_Utilities.createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            c = Betsson_TEST_Utilities.createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, brand,'VIP_Diamond','VIP_Diamond',a);
            
            c.Value_Segment__c='NONE';
            c.Monthly_Segment__c='NONE';
            
            Update c;
        }
        
        Contact cont = [SELECT Hidden_Contact__c,KAM_Removal_TimeStamp__c,Brand_Name__c,KAM_Profile__c,ownerID From Contact WHERE ID =: c.ID];
        Betsson_Contact_Assignment_SVC.assignContactsToSystemUsers(new List<Contact>{cont} , true);
        
        Test.stopTest();
    }    
    
}