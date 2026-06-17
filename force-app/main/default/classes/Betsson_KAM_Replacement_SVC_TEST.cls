@isTest
public with sharing class Betsson_KAM_Replacement_SVC_TEST {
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
            
    static testmethod void test_Full_initiateKeyAccountManagerReplacement() {
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','MyCustomRole2',true,true,'xx.yyy.testcla11ss@betssongroup.com');
        insert u1;
        User u2 = Betsson_TEST_Utilities.getUser('TA', 'xx','yyyy','xx.yyyy@betssongroup.com','MyCustomRole2',true,true,'xx.yyyy.testcla22ss@betssongroup.com');
        insert u2;
        List<Brand__c> brands=new List<Brand__c>();
        System.runAs(u1){ 

            brands.add(new Brand__c(Name ='NordicBetTest', Brand_ID_Platform__c = '23', Acronym__c = 'NBT'));
            brands.add(new Brand__c(Name ='BetsafeTest', Brand_ID_Platform__c = '23', Acronym__c = 'NBT'));  
            insert brands;
            
            Country__c country = new Country__c();
            country.Name= 'Test C'; 
            insert country;

            // Create a test KAM profile
            KAM_Profile__c fromKAMProfile  = Betsson_TEST_Utilities.createKAMProfile(u1, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
            insert fromKAMProfile;

            KAM_Profile__c toKAMProfile = Betsson_TEST_Utilities.createKAMProfile(u2, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
            insert toKAMProfile;

            // Create test KAM Profile Brands
            KAM_Profile_Brand__c fromKAMProfileBrand = new KAM_Profile_Brand__c();
            fromKAMProfileBrand.KAM_Profile__c = fromKAMProfile.Id;
            fromKAMProfileBrand.Brand__c = brands[0].id;
            insert fromKAMProfileBrand;

            // Create test KAM Profile Countries
            KAM_Profile_Country__c fromKAMProfileCountry = new KAM_Profile_Country__c();
            fromKAMProfileCountry.KAM_Profile__c = fromKAMProfile.Id;
            fromKAMProfileCountry.Country__c = country.Id;
            insert fromKAMProfileCountry;

            // Create test Brand Market Assignments
            Brand_Market_Assignment__c fromBrandMarketAssignment = new Brand_Market_Assignment__c();
            fromBrandMarketAssignment.KAM_Profile__c = fromKAMProfile.Id;
            fromBrandMarketAssignment.Brand__c = fromKAMProfileBrand.Brand__c;
            fromBrandMarketAssignment.Country__c = fromKAMProfileCountry.Country__c;
            insert fromBrandMarketAssignment;


            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, brands[0],'VIP',a);
            
            // Call the "initiateKeyAccountManagerReplacement" method and pass the "from_KAM_Profile_ID_AND_to_KAM_Profile_IDs" list
            Betsson_KAM_Replacement_SVC.FLOW_Variables_SVC fv =new Betsson_KAM_Replacement_SVC.FLOW_Variables_SVC();
            fv.from_KAM_Profile_ID=fromKAMProfile.Id;
            fv.to_KAM_Profile_ID=toKAMProfile.Id;
            fv.isPartialReplacement=false;
            fv.hasPendingReplacementJobs=false;

            List<Betsson_KAM_Replacement_SVC.FLOW_Variables_SVC> flowVars = new List<Betsson_KAM_Replacement_SVC.FLOW_Variables_SVC> {fv };
            Betsson_KAM_Replacement_SVC.initiateKeyAccountManagerReplacement(flowVars);

            // Verify that the "from_KAM_Profile" KAM Profile has its "KAM_Replacement_Status__c" field updated to "InProgress"
            KAM_Profile__c updatedFromKAMProfile = [SELECT Id, KAM_Replacement_Status__c FROM KAM_Profile__c WHERE Id = :fromKAMProfile.Id];
            System.assertEquals(updatedFromKAMProfile.KAM_Replacement_Status__c, 'InProgress');
        }
    }
    static testmethod void test_Partial_initiateKeyAccountManagerReplacement() {
        String TEST_REPORT_ID = System.Label.KAM_Replacement_APEX_TEST_Report_Name;
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','MyCustomRole2',true,true,'xx.yyy.testcla11ss@betssongroup.com');
        insert u1;
        User u2 = Betsson_TEST_Utilities.getUser('TA', 'xx','yyyy','xx.yyyy@betssongroup.com','MyCustomRole2',true,true,'xx.yyyy.testcla22ss@betssongroup.com');
        insert u2;
        List<Brand__c> brands=new List<Brand__c>();
        
        System.runAs(u1){ 

            brands.add(new Brand__c(Name ='NordicBetTest', Brand_ID_Platform__c = '23', Acronym__c = 'NBT'));
            brands.add(new Brand__c(Name ='BetsafeTest', Brand_ID_Platform__c = '23', Acronym__c = 'NBT'));  
            insert brands;
            
            Country__c country = new Country__c();
            country.Name= 'Test C'; 
            insert country;

            // Create a test KAM profile
            KAM_Profile__c fromKAMProfile  = Betsson_TEST_Utilities.createKAMProfile(u1, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
            insert fromKAMProfile;

            KAM_Profile__c toKAMProfile = Betsson_TEST_Utilities.createKAMProfile(u2, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
            insert toKAMProfile;

            // Create test KAM Profile Brands
            KAM_Profile_Brand__c fromKAMProfileBrand = new KAM_Profile_Brand__c();
            fromKAMProfileBrand.KAM_Profile__c = fromKAMProfile.Id;
            fromKAMProfileBrand.Brand__c = brands[0].id;
            insert fromKAMProfileBrand;

            // Create test KAM Profile Countries
            KAM_Profile_Country__c fromKAMProfileCountry = new KAM_Profile_Country__c();
            fromKAMProfileCountry.KAM_Profile__c = fromKAMProfile.Id;
            fromKAMProfileCountry.Country__c = country.Id;
            insert fromKAMProfileCountry;

            // Create test Brand Market Assignments
            Brand_Market_Assignment__c fromBrandMarketAssignment = new Brand_Market_Assignment__c();
            fromBrandMarketAssignment.KAM_Profile__c = fromKAMProfile.Id;
            fromBrandMarketAssignment.Brand__c = fromKAMProfileBrand.Brand__c;
            fromBrandMarketAssignment.Country__c = fromKAMProfileCountry.Country__c;
            insert fromBrandMarketAssignment;
            

            // Call the "initiateKeyAccountManagerReplacement" method and pass the "from_KAM_Profile_ID_AND_to_KAM_Profile_IDs" list
            Betsson_KAM_Replacement_SVC.FLOW_Variables_SVC fv =new Betsson_KAM_Replacement_SVC.FLOW_Variables_SVC();
            fv.from_KAM_Profile_ID=fromKAMProfile.Id;
            fv.to_KAM_Profile_ID=toKAMProfile.Id;
            fv.isPartialReplacement=true;
            fv.ReportIds=TEST_REPORT_ID;
            fv.hasPendingReplacementJobs=false;

            List<Betsson_KAM_Replacement_SVC.FLOW_Variables_SVC> flowVars = new List<Betsson_KAM_Replacement_SVC.FLOW_Variables_SVC> {fv };
            Betsson_KAM_Replacement_SVC.initiateKeyAccountManagerReplacement(flowVars);

            // Verify that the "from_KAM_Profile" KAM Profile has its "KAM_Replacement_Status__c" field updated to "InProgress"
            KAM_Profile__c updatedFromKAMProfile = [SELECT Id, KAM_Replacement_Status__c FROM KAM_Profile__c WHERE Id = :fromKAMProfile.Id];
            System.assertEquals(updatedFromKAMProfile.KAM_Replacement_Status__c, 'InProgress');
        }
    }
    static testmethod void test_TransferContacts() {
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','MyCustomRole2',true,true,'xx.yyy.testcla11ss@betssongroup.com');
        insert u1;
        User u2 = Betsson_TEST_Utilities.getUser('TA', 'xx','yyyy','xx.yyyy@betssongroup.com','MyCustomRole2',true,true,'xx.yyyy.testcla22ss@betssongroup.com');
        insert u2;
        List<Brand__c> brands=new List<Brand__c>();
        System.runAs(u1){ 

            brands.add(new Brand__c(Name ='NordicBetTest', Brand_ID_Platform__c = '23', Acronym__c = 'NBT'));
            brands.add(new Brand__c(Name ='BetsafeTest', Brand_ID_Platform__c = '23', Acronym__c = 'NBT'));  
            insert brands;
            
            Country__c country = new Country__c();
            country.Name= 'Test C'; 
            insert country;

            // Create a test KAM profile
            KAM_Profile__c fromKAMProfile  = Betsson_TEST_Utilities.createKAMProfile(u1, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
            insert fromKAMProfile;

            KAM_Profile__c toKAMProfile = Betsson_TEST_Utilities.createKAMProfile(u2, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,True,False,True);
            insert toKAMProfile;

            // Create test KAM Profile Brands
            KAM_Profile_Brand__c fromKAMProfileBrand = new KAM_Profile_Brand__c();
            fromKAMProfileBrand.KAM_Profile__c = fromKAMProfile.Id;
            fromKAMProfileBrand.Brand__c = brands[0].id;
            insert fromKAMProfileBrand;

            // Create test KAM Profile Countries
            KAM_Profile_Country__c fromKAMProfileCountry = new KAM_Profile_Country__c();
            fromKAMProfileCountry.KAM_Profile__c = fromKAMProfile.Id;
            fromKAMProfileCountry.Country__c = country.Id;
            insert fromKAMProfileCountry;

            // Create test Brand Market Assignments
            Brand_Market_Assignment__c fromBrandMarketAssignment = new Brand_Market_Assignment__c();
            fromBrandMarketAssignment.KAM_Profile__c = fromKAMProfile.Id;
            fromBrandMarketAssignment.Brand__c = fromKAMProfileBrand.Brand__c;
            fromBrandMarketAssignment.Country__c = fromKAMProfileCountry.Country__c;
            insert fromBrandMarketAssignment;

            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, brands[0],'VIP',a);
            Betsson_KAM_Replacement_SVC.transferRecords(new List<sObject>{c},fromKAMProfile,toKAMProfile);
        }
    }
}