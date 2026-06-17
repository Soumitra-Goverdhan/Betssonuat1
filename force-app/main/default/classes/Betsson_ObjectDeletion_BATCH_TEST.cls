/* 
About
------
Description: test class that covers the scenarios in Betsson_ObjectDeletion_BATCH
Created Date: Oct 2023

History
-------
Created : Oct 2023 Jyothirmai M

*/
@isTest
public with sharing class Betsson_ObjectDeletion_BATCH_TEST {
    static testmethod void test_TaskDeletion() {
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','MyCustomRole2',true,true,'xx.yyy.sobd.task@betssongroup.com');
        insert u1;
        System.runAs(u1){ 
            SchduledObjectDeletion__c sod=SchduledObjectDeletion__c.getOrgDefaults();
            
            sod.Is_Communication_Task_Deletion_Active__c=true;
            sod.Communication_Task_Grace_Period__c=0;
            sod.Is_VIP_Standard_Task_Deletion_Active__c=true;
            sod.VIP_Standard_Task_Grace_Period__c=0;
            sod.Is_UserAccount_Contact_Deletion_Active__c=true;
            sod.UserAccount_Contact_Grace_Period__c=0;
            sod.Is_CustomerAccountDeletion_Active__c=true;
            sod.CustomerAccountGrace_Period__c=0;
            upsert sod;
            
            Betsson_ObjectDeletion_BATCH bca_batch=new Betsson_ObjectDeletion_BATCH();
            Database.executeBatch(bca_batch,5);
        }
    }
    static testmethod void test_ContactDeletion() {
        Test.startTest();
        List<User> users=new List<User>();
        users.add(Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','x1',true,true,'xx.c1.sobd.con@betssongroup.com'));
        users.add(Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','x2',true,true,'xx.c2.sobd.con@betssongroup.com'));
        users.add(Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','x3',true,true,'xx.c3.sobd.con@betssongroup.com'));
        insert users;
        System.runAs(users[0]){ 
            SchduledObjectDeletion__c sod=SchduledObjectDeletion__c.getOrgDefaults();
            
            sod.Is_Communication_Task_Deletion_Active__c=true;
            sod.Communication_Task_Grace_Period__c=0;
            sod.Is_VIP_Standard_Task_Deletion_Active__c=true;
            sod.VIP_Standard_Task_Grace_Period__c=0;
            sod.Is_UserAccount_Contact_Deletion_Active__c=true;
            sod.UserAccount_Contact_Grace_Period__c=-1;
            sod.Is_CustomerAccountDeletion_Active__c=true;
            sod.CustomerAccountGrace_Period__c=0;
            upsert sod;
            System.runAs(users[1]){ 
                String userAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
                List<Contact> cons=new List<Contact>(); 
                cons.add(new Contact(FirstName='Test', LastName='Contact1',Value_Segment__c='VIPds',customerGuid__c='VIP_Contact1',RecordTypeId=userAccount_RecordTypeId,Hidden_Contact__c=true));
                cons.add(new Contact(FirstName='Test', LastName='Contact2',Value_Segment__c='VIPds',customerGuid__c='VIP_KeyAccount_Contact2',RecordTypeId=userAccount_RecordTypeId,Hidden_Contact__c=true));
                insert cons;
                System.runAs(users[2]){ 
                    Betsson_ObjectDeletion_BATCH bca_batch=new Betsson_ObjectDeletion_BATCH('CONTACT_DELETION');
                    Database.executeBatch(bca_batch,5);
                }
            }
            
        }
    }
    static testmethod void test_AccountDeletion() {
        Test.startTest();
        List<User> users=new List<User>();
        users.add(Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','x1',true,true,'xx.c1.sobd.con@betssongroup.com'));
        users.add(Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','x2',true,true,'xx.c2.sobd.con@betssongroup.com'));
        users.add(Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','x3',true,true,'xx.c3.sobd.con@betssongroup.com'));
        insert users;
        System.runAs(users[0]){ 
            String customerAccount_RecordTypeId=Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
            SchduledObjectDeletion__c sod=SchduledObjectDeletion__c.getOrgDefaults();
            
            sod.Is_Communication_Task_Deletion_Active__c=true;
            sod.Communication_Task_Grace_Period__c=0;
            sod.Is_VIP_Standard_Task_Deletion_Active__c=true;
            sod.VIP_Standard_Task_Grace_Period__c=0;
            sod.Is_UserAccount_Contact_Deletion_Active__c=true;
            sod.UserAccount_Contact_Grace_Period__c=-0;
            sod.Is_CustomerAccountDeletion_Active__c=true;
            sod.CustomerAccountGrace_Period__c=-1;
            upsert sod;
            System.runAs(users[1]){ 
                Account acc=new Account(Email__c='t@t.com',Name='testDeletion',RecordTypeId=customerAccount_RecordTypeId);
                insert acc;
                System.runAs(users[2]){ 
                    Betsson_ObjectDeletion_BATCH bca_batch=new Betsson_ObjectDeletion_BATCH('ACCOUNT_DELETION');
                    Database.executeBatch(bca_batch,5);
                }
            }
            
        }
    }
}