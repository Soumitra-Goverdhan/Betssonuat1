@isTest
public with sharing class Betsson_Contact_AssignmentUtility_TEST {
    @isTest
    public static void test_ContactAssignmentUtility(){        
        Test.startTest();
        
        Country__c country = new Country__c();
        Brand__c brand = new Brand__c();
        KAM_Profile__c kam = new KAM_Profile__c();
        
        
        User u1 =Betsson_TEST_Utilities.createUser('u1', 'u1','u1','u1@betssongroup.com','MyCustomRole2','u1.testclass@betssongroup.com');
        System.runAs(u1){           
            country = Betsson_TEST_Utilities.createCountry('Peru','PE');
            brand = Betsson_TEST_Utilities.createBrand('Betsson',null);
            Map<String, Map<String, Country__c>> coutriesBtkey=Betsson_Contact_AssignmentUtility_SVC.getRowCountryMaps();
            Map<Id,Brand__c> branbById=Betsson_Brand_SVC.getBrandsById();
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
                Map<String, Contact> contactByGUID=Betsson_Contact_AssignmentUtility_SVC.getContactsByCustomerId(new List<Contact>{c1});
                Set<Id> kamIds = new Set<Id>{ u1.Id };
                Map<String, Contact> contactByCustomerId = new Map<String, Contact>();
                Map<String, Integer> counts = Betsson_Contact_AssignmentUtility_SVC.getContactCountsByKAM(kamIds,contactByCustomerId);
            }        
        }       
        Test.stopTest();
    } 
    @isTest
    public static void test_getContactAssignmentKeys() {
        Test.startTest();
        UTIL_OrgSettings.getValidAssignmentDayBrandGroups();
        UTIL_OrgSettings.get_VIP_SegmentsByBrandGroup();
        Set<String> keysForUsers = Betsson_Contact_AssignmentUtility_SVC.getContactAssignmentKeys('Users_Accounts');
        Set<String> keysForContacts = Betsson_Contact_AssignmentUtility_SVC.getContactAssignmentKeys('Contact');
        Test.stopTest();
    }  
}