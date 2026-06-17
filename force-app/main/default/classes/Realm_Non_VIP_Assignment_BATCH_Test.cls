@isTest
public class Realm_Non_VIP_Assignment_BATCH_Test {
static testmethod void test_HiddenContactsAssignments() {
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','MyCustomRole2',true,true,'xx.yyy.testcla11ss@betssongroup.com');
        insert u1;
        System.runAs(u1){ 
            List<Contact> cons=new List<Contact>(); 
            DateTIme graceperiod=System.now().addMonths(-4);
            cons.add(new Contact(FirstName='Test', LastName='Contact1',Value_Segment__c='NOValue',RealmContact__c=true,customerGuid__c='NOValue_Contact1',KAM_Removal_TimeStamp__c=graceperiod));
            cons.add(new Contact(FirstName='Test', LastName='Contact2',Value_Segment__c='NOValue',RealmContact__c=true,customerGuid__c='NOValue_Contact2',KAM_Removal_TimeStamp__c=graceperiod));
            insert cons;
            Realm_Non_VIP_Assignment_BATCH non_VIP_Batch=new Realm_Non_VIP_Assignment_BATCH();
            Database.executeBatch(non_VIP_Batch,5);
        }
    }
}