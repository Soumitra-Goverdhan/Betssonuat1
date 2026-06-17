@IsTest
public class Betsson_HiddenContacts_Batch_TEST {
     @IsTest
    static void testOwnerRevertedFromHistory() {

        User prevOwner;
        User systemOwner;

        System.runAs(new User(Id=UserInfo.getUserId())){ 
            prevOwner = Betsson_TEST_Utilities.getUser('TA','Prev','Owner','prev@betssongroup.com','RolePrev',true,true,'prev.owner@test.com'); 
            insert prevOwner; 
            Betsson_TEST_Utilities.customSettings_CentralCRM(); 
            systemOwner = new User(Id=Central_CRM__c.getOrgDefaults().UserID__c); 
        }

        Country__c country = Betsson_TEST_Utilities.createCountry('Peru','PE'); 
        Brand__c brand = Betsson_TEST_Utilities.createBrand('Betsson','TECHSSON'); 
        Account acc = Betsson_TEST_Utilities.createAccount('TestAcc',Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());

        Contact c = Betsson_TEST_Utilities.createContact('HistoryTest',UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact(),country,brand,'VIP','VIP',acc);  
        c.Hidden_Contact__c=true;
        update c;
        Test.startTest(); 
        Database.executeBatch(new Betsson_HiddenContacts_Batch(),1); 
        Test.stopTest();

        
    }

}