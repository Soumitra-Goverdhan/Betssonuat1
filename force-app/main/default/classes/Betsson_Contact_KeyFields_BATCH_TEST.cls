@isTest
public with sharing class Betsson_Contact_KeyFields_BATCH_TEST {
   @isTest
    public static void Contact_KeyFields_BATCH(){        
        Test.startTest();
        
        Country__c country = new Country__c();
        Brand__c brand = new Brand__c();
        KAM_Profile__c kam = new KAM_Profile__c();
        
        User u1 =Betsson_TEST_Utilities.createUser('u1', 'u1','u1','u1@betssongroup.com','MyCustomRole2','u1.testclass@betssongroup.com');
        System.runAs(u1){           
            country = Betsson_TEST_Utilities.createCountry('Peru','PE');
            brand = Betsson_TEST_Utilities.createBrand('Betsson',null);
            
            String userAccount_RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(); 
            Account a = Betsson_TEST_Utilities.createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            Contact c1 = Betsson_TEST_Utilities.createContact('Test1',userAccount_RecordTypeId,country, brand,'VIP_DIAMOND','VIP_DIAMOND',a);  
            c1.First_Deposit_Date__c=Date.today().addDays(-100);
            c1.Record_Type_Segment_Brand_Group__c = null;
            c1.Brand_Group__c =null;
            c1.Monthly_Segment__c ='VIP_KEYACCOUNT';
            update c1;       
            Betsson_Contact_KeyFields_BATCH bca_batch=new Betsson_Contact_KeyFields_BATCH();
            Database.executeBatch(bca_batch,40);           
                   
        }       
        Test.stopTest();
    } 
    
}