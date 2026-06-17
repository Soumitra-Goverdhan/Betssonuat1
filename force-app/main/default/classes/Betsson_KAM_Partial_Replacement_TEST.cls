@isTest
public with sharing class Betsson_KAM_Partial_Replacement_TEST {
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
    static testmethod void test_KAM_Partial_Replacement() {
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

            Account a = createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c = createContact('Agius',Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),country, brands[0],'VIP',a);
            
            Excluded_Contacts__c ec1=new Excluded_Contacts__c(Contact__c=c.Id,Excluded_From__c=fromKAMProfile.Id);
            insert ec1;

            Reports.ReportMetadata reportMetadata = Reports.ReportManager.describeReport(TEST_REPORT_ID).getReportMetadata();
      
            // Add a filter.
            List<Reports.ReportFilter> filters = new List<Reports.ReportFilter>(); 
            Reports.ReportFilter newFilter = new Reports.ReportFilter();
            newFilter.setColumn('Contact.Id');
            newFilter.setOperator('equals');
            newFilter.setValue(c.Id);
            filters.add(newFilter);
            reportMetadata.setReportFilters(filters);
            Map<String,Integer> columnIndexByColumnName=Betsson_KAM_Replacement_SVC.getRecordIdcolumnIndexByColumnNames(TEST_REPORT_ID);
            
            Betsson_KAM_Partial_Replacement_BATCH batchClass = new Betsson_KAM_Partial_Replacement_BATCH( fromKAMProfile.Id, toKAMProfile.Id,new Set<String>{TEST_REPORT_ID},TEST_REPORT_ID,columnIndexByColumnName,false);
            // Start the batch process
            Database.executeBatch(batchClass, 200);
        }
    }   
}