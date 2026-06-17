/* 
About
------
Description: Test class to cover the scenarios implemented in class Betsson_DML_SVC_TEST.
Created Date: Feb 2024

History
-------
Created : Jan 2024 Jyothirmai M

*/
@isTest
public with sharing class Betsson_DML_SVC_TEST {
    public static testmethod void updateRecordSuccess_Test(){ 
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla11ss@betssongroup.com');
        insert u1;
        User u2 = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard1','Tasha.Attard1@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla22ss@betssongroup.com');
        insert u2;
        System.runAs(u1){ 
            
            Account a=new Account(Name = 'Test',Email__c='test@test.com', RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            insert a;                  
            System.runAs(u2){
                Betsson_DML_SVC.updateRecord(a);
            }
        }
        Test.stopTest();  
	}
    public static testmethod void updateRecordFail_Test(){ 
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard','Tasha.Attard@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla11ss@betssongroup.com');
        insert u1;
        User u2 = Betsson_TEST_Utilities.getUser('TA', 'Tasha','Attard1','Tasha.Attard1@betssongroup.com','MyCustomRole2',true,true,'Tasha.Attard.testcla22ss@betssongroup.com');
        insert u2;
        System.runAs(u1){ 
            
            Account a=new Account(Name = 'Test',Email__c='test@test.com', RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer Account').getRecordTypeId());
            System.runAs(u2){
                Betsson_DML_SVC.updateRecord(a);
            }
        }
        Test.stopTest();  
	}
}