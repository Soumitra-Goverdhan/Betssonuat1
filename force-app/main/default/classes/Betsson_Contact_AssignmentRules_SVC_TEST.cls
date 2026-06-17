@isTest
private class Betsson_Contact_AssignmentRules_SVC_TEST {
    @isTest
    public static void test_OneContender_executeContactAssignmentRules(){        
        Test.startTest();
        Country__c country = new Country__c();
        Brand__c brand = new Brand__c();
        KAM_Profile__c kam = new KAM_Profile__c();
        User u1 =Betsson_TEST_Utilities.createUser('u1', 'u1','u1','u1@betssongroup.com','MyCustomRole2','u1.testclass@betssongroup.com');
        System.runAs(u1){           
            country = Betsson_TEST_Utilities.createCountry('Peru','PE');
            brand = Betsson_TEST_Utilities.createBrand('Betsson',null);
            kam  = Betsson_TEST_Utilities.createKAMProfile(u1, Schema.SObjectType.KAM_Profile__c.getRecordTypeInfosByName().get('KAM Profile').getRecordTypeId(),True,False,true,True);
            AssignmentRule__c keyAccount_kam_ar = Betsson_TEST_Utilities.createMonthlySegmentAssignmentRule(kam, country, brand,'VIP_KEYACCOUNT');
            AssignmentRule__c diamond_kam_ar = Betsson_TEST_Utilities.createMonthlySegmentAssignmentRule(kam, country, brand,'VIP_DIAMOND');  
            Betsson_TEST_Utilities.customSettings_CentralCRM();
            Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
            User t_ccrm = new User(Id=ccrm_settings.UserID__c);
            System.runAs(t_ccrm){
                String userAccount_RecordTypeId=Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(); 
                Account a = Betsson_TEST_Utilities.createAccount('Test',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
                Contact c1 = Betsson_TEST_Utilities.createContact('Test1',userAccount_RecordTypeId,country, brand,'VIP_DIAMOND','VIP_DIAMOND',a);  
                c1.First_Deposit_Date__c=Date.today().addDays(-100);
                c1.Monthly_Segment__c ='VIP_KEYACCOUNT';
                update c1;                  
            }        
        }       
        Test.stopTest();
    } 
    @isTest
    public static void test_MultiContender_executeContactAssignmentRules(){        
        Test.startTest();      
        User u1 =Betsson_TEST_Utilities.createUser('u1', 'u1','u1','u1@betssongroup.com','MyCustomRole1','u1.testclass@betssongroup.com');
        User u2 =Betsson_TEST_Utilities.createUser('u2', 'u2','u2','u2@betssongroup.com','MyCustomRole2','u2.testclass@betssongroup.com');
        System.runAs(u1){    
            Country__c country = Betsson_TEST_Utilities.createCountry('Peru','PE');
        	Brand__c brand = Betsson_TEST_Utilities.createBrand('Betsson',null);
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
                c1.Monthly_Segment__c ='VIP_KEYACCOUNT';
                c1.First_Deposit_Date__c=Date.today().addDays(-100);
                c1.OwnerId =t_ccrm.id;
                update c1; 
                
                c1.Preferred_KAM__c=refreshedKAMs[1].KAM__c;
                c1.Monthly_Segment__c ='VIP_DIAMOND';
                c1.Next_Birthday__c = Date.today().addDays(-10);
               c1.Next_Anniversary__c = Date.today().addDays(-5);
                update c1; 
                                  
            }        
        }       
        Test.stopTest();
    }
  
}