@IsTest
public class Betsson_Contact_History_BATCH_TEST {
    
    @IsTest
    static void test_ContactHistoryBatch_FullCoverage() {
        
        User u1 = Betsson_TEST_Utilities.createUser('u1','u1','u1','u1@betssongroup.com','MyCustomRole1','u1.testclass@betssongroup.com');
        User u2 = Betsson_TEST_Utilities.createUser('u2','u2','u2','u2@betssongroup.com','MyCustomRole2','u2.testclass@betssongroup.com');
        
        Betsson_TEST_Utilities.customSettings_CentralCRM();
        Central_CRM__c ccrm = Central_CRM__c.getOrgDefaults();
        User crmUser = new User(Id = ccrm.UserID__c);
        
        System.runAs(u1) {
            
            Country__c country = Betsson_TEST_Utilities.createCountry('Peru','PE');
            Brand__c brand = Betsson_TEST_Utilities.createBrand('Betsson','TECHSSON');
            Id accRtId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId();
            Account acc = Betsson_TEST_Utilities.createAccount('TestAcc', accRtId);
            
            Id pvipRtId = UTIL_OrgSettings.getRecordTypeId_pvipOnContact();
            String brandGroup ='TECHSSON' ;
            
            Contact pvipCon = Betsson_TEST_Utilities.createContact('PVIP', pvipRtId, country, brand, 'VIP_DIAMOND','VIP_DIAMOND', acc);
            pvipCon.Brand_Group__c = brandGroup;
            pvipCon.customerGuid__c = 'GUID-PVIP';
            update pvipCon;
            
            
            
            Test.startTest();
            Database.executeBatch(
                new Betsson_Contact_History_BATCH(
                    new Set<Id>(),  
                    200,            
                    1                
                ),
                200
            );
            Test.stopTest();
        }
    }
    
    
    @IsTest
    static void test_isValidSegment() {
        Map<String, Set<String>> vipSeg = new Map<String, Set<String>>{
            'Betsson' => new Set<String>{'VIP_DIAMOND','VIP_KEYACCOUNT'}
        };
            System.assertEquals(true, Betsson_Contact_History_BATCH.isValidSegment('VIP_DIAMOND','Betsson',vipSeg));
        System.assertEquals(false, Betsson_Contact_History_BATCH.isValidSegment('INVALID','Betsson',vipSeg));
    }
}