/* 
About
------
Description: test class that covers the scenarios in Betsson_Contact_Assignment_BATCH
Created Date: Jun 2023

History
-------
Created : Jun 2023 Jyothirmai M

*/
@isTest
public with sharing class Betsson_Contact_Assignment_BATCH_TEST {

    @isTest
    public static void test_VIP_ContactBatchAssignment(){        
        Test.startTest();
        
        User u1 =Betsson_TEST_Utilities.createUser('u1', 'u1','u1','u1@betssongroup.com','MyCustomRole1','u1.testclass@betssongroup.com');
        User u2 =Betsson_TEST_Utilities.createUser('u2', 'u2','u2','u2@betssongroup.com','MyCustomRole2','u2.testclass@betssongroup.com');
        System.runAs(u1){    
            Country__c country = Betsson_TEST_Utilities.createCountry('Peru','PE');
            Brand__c brand = Betsson_TEST_Utilities.createBrand('Betsson','TECHSSON');
            String kamRecorTypeId=Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId();
            List<User> users = new List<User>{ u1, u2 };
            List<String> segments = new List<String>{ 'VIP_KEYACCOUNT', 'VIP_DIAMOND' };
            List<KAM_Profile__c> kamProfiles = new List<KAM_Profile__c>();
            List<AssignmentRule__c> assignmentRules = new List<AssignmentRule__c>();
            
            // Create KAM profiles and assignment rules
            for (User u : users) {
                KAM_Profile__c kam = Betsson_TEST_Utilities.createKAMProfile(u, kamRecorTypeId, false, true, true, true);
                kamProfiles.add(kam);                
            }
            
            // Query KAM profiles after insert
            List<Id> kamIds = new List<Id>();
            for (KAM_Profile__c kam : kamProfiles) {
                if (kam != null && kam.Id != null) kamIds.add(kam.Id);
            }
            
            List<KAM_Profile__c> refreshedKAMs = [SELECT Id, Name,KAM__c FROM KAM_Profile__c WHERE Id IN :kamIds];
            for (KAM_Profile__c kam : refreshedKAMs) {
                for (String segment : segments) {
                    Betsson_TEST_Utilities.createMonthlySegmentAssignmentRule(kam, country, brand, segment);
                }
            }
            
            String userAccount_RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(); 
            Account a = Betsson_TEST_Utilities.createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c1 = Betsson_TEST_Utilities.createContact('Test1',userAccount_RecordTypeId,country, brand,'VIP_DIAMOND','VIP_DIAMOND',a);  
            
            Betsson_TEST_Utilities.customSettings_CentralCRM();
            Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
            User t_ccrm = new User(Id=ccrm_settings.UserID__c);
            
            System.runAs(t_ccrm){
                c1.Monthly_Segment__c ='VIP_DIAMOND';
                c1.First_Deposit_Date__c=Date.today().addDays(-100);
                c1.OwnerId =t_ccrm.id;
                update c1; 
                Betsson_Contact_Assignment_BATCH bca_batch=new Betsson_Contact_Assignment_BATCH( Betsson_Contact_Assignment_BATCH.BatchMode.VIP_ASSIGNMENT);
                Database.executeBatch(bca_batch,5);              
            }        
        }       
        Test.stopTest();
    }
    
    /*static testmethod void test_runContactAssignmentBatch() {
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','MyCustomRole2',true,true,'xx.yyy.testcla11ss@betssongroup.com');
        insert u1;
        System.runAs(u1){ 
            Betsson_Contact_Assignment_SVC.FLOW_Variables_SVC fv=new Betsson_Contact_Assignment_SVC.FLOW_Variables_SVC();
            fv.fromDateTime=System.now().addDays(-1);
            fv.toDateTime=System.now();
            Betsson_Contact_Assignment_BATCH.runContactAssignmentBatch(new List<Betsson_Contact_Assignment_SVC.FLOW_Variables_SVC>{fv});
        }
    }*/
    static testmethod void test_PVIPConversionAssignments() {
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'xx', 'yyy', 'xx.yyy@betssongroup.com', 'MyCustomRole2', true, true, 'xx.yyy.testcla11ss@betssongroup.com');
        insert u1;
        System.runAs(u1) {
            Brand__c brand = Betsson_TEST_Utilities.createBrand('Betsson','TECHSSON');
            List<Contact> cons = new List<Contact>{ 
                new Contact(FirstName='PVIP',LastName='User',Monthly_Segment__c='VIP_KEYACCOUNT',First_Deposit_Date__c=Date.today().adddays(-100),
                    customerGuid__c='PVIP_Contact1',
                    PVIP_Steps_Completed__c=true,
                    Managed_PVIP__c=true,
                    Brand_Name__c=brand.Id, 
                    RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId()
                )
           };
            insert cons;
            Betsson_Contact_Assignment_BATCH bca_batch = new Betsson_Contact_Assignment_BATCH(Betsson_Contact_Assignment_BATCH.BatchMode.PVIP_CONVERSION);
            Database.executeBatch(bca_batch, 5);
        }
    }
    
    
}