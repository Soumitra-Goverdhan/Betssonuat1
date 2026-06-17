@isTest
public with sharing class Betsson_KAM_Replacement_BATCH_TEST {
    static testmethod void test_KAM_TransferContacts() {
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

            Contact c1 = new Contact(FirstName='Test', LastName='Contact1', KAM_Profile__c=fromKAMProfile.Id, OwnerId=u1.Id);
            insert c1;
            Contact c2 = new Contact(FirstName='Test', LastName='Contact2', KAM_Profile__c=fromKAMProfile.Id, OwnerId=u1.Id);
            insert c2;
            Excluded_Contacts__c ec1=new Excluded_Contacts__c(Contact__c=c1.Id,Excluded_From__c=fromKAMProfile.Id);
            insert ec1;
                // Create an instance of the Betsson_KAM_Replacement_BATCH class
            Betsson_KAM_Replacement_BATCH batchClass = new Betsson_KAM_Replacement_BATCH( fromKAMProfile.Id, toKAMProfile.Id);

            // Start the batch process
            Database.executeBatch(batchClass, 200);
        }
    }
    static testmethod void test_KAM_TransferExludedContacts() {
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

            Contact c1 = new Contact(FirstName='Test', LastName='Contact1', KAM_Profile__c=fromKAMProfile.Id, OwnerId=u1.Id);
            insert c1;
            Contact c2 = new Contact(FirstName='Test', LastName='Contact2', KAM_Profile__c=fromKAMProfile.Id, OwnerId=u1.Id);
            insert c2;

            Excluded_Contacts__c ec1=new Excluded_Contacts__c(Contact__c=c1.Id,Excluded_From__c=fromKAMProfile.Id);
            insert ec1;
            Excluded_Contacts__c ec2=new Excluded_Contacts__c(Contact__c=c2.Id,Excluded_From__c=fromKAMProfile.Id,Included_to__c=fromKAMProfile.Id);
            insert ec2;

                // Create an instance of the Betsson_KAM_Replacement_BATCH class
            Betsson_KAM_Replacement_BATCH batchClass = new Betsson_KAM_Replacement_BATCH('TRANSFER_EXCLUDED_CONTACTS', fromKAMProfile.Id, toKAMProfile.Id,false);

            // Start the batch process
            Database.executeBatch(batchClass, 200);
            
        }
    }
}