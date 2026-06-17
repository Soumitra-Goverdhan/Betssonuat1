@isTest
public class Techsson_VIPReAssignmentBatch_TEST {
    public static testmethod void TestContactWithFDD(){ 
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla11ss@betssongroup.com');
        insert u1;
        User u2 = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard1','Tasha.Attard1@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla22ss@betssongroup.com');
        insert u2;
        List<Brand__c> brands=new List<Brand__c>();
        System.runAs(u1){ 
            
            brands.add(new Brand__c(Name ='NordicBetTest', Brand_ID_Platform__c = '23', Acronym__c = 'NBT'));
            brands.add(new Brand__c(Name ='BetsafeTest', Brand_ID_Platform__c = '23', Acronym__c = 'NBT'));  
            insert brands;
            
            Account a=new Account(Name = 'Test',Email__c='test@test.com', RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            insert a;
            
            contact c1= Betsson_TEST_Utilities.getContact('Madeleine', 'Test Markne', brands[0], true, 'test@test.com', Schema.SObjectType.Contact.getRecordTypeInfosByName().get('Users Accounts').getRecordTypeId(),a);
            c1.OwnerId=u1.Id;
            c1.KAM_Profile__c=null;
            c1.Monthly_Segment__c ='VIP_DIAMOND';
            c1.customerGuid__c ='5D775042-32DB-47D7-947C-31B5BB16DE46';
            c1.Execute_Batch_Assignment__c=True;
            c1.Zecure_Contact__c=false;
            c1.RealmContact__c=false;
            c1.First_Deposit_Date__c = Date.today().addMonths(-3);
            insert c1;
            
            Techsson_VIPReAssignmentBatch bca_batch=new Techsson_VIPReAssignmentBatch();
            Database.executeBatch(bca_batch);
            
            Techsson_VIPReAssignmentBatch scheduler = new Techsson_VIPReAssignmentBatch();
            scheduler.execute(null); 
            
        }
        Test.stopTest();  
    }
}