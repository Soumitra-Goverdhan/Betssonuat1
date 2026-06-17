/* 
About
------
Description: test class that covers the scenarios in Betsson_Brand_SVC
Created Date: nov 25 2025

History
-------
Created : nov 25 2025 Jyothirmai M

*/
@isTest
public with sharing class Betsson_Brand_SVC_TEST {
     static testmethod void test_BetssonBrandSVC() {
        Test.startTest();
        User u1 = Betsson_TEST_Utilities.getUser('TA', 'xx','yyy','xx.yyy@betssongroup.com','MyCustomRole2',true,true,'xx.yyy.testcla11ss@betssongroup.com');
        insert u1;
        System.runAs(u1){ 
            Betsson_Brand_SVC.getBrandGroupById();
            Betsson_Brand_SVC.getZecureBrands();
            Betsson_Brand_SVC.getBrandsById();
            Brand__c brand = Betsson_TEST_Utilities.createBrand('Betsson','TECHSSON');
            Map<String,String> brandNameByCustomerId=new Map<String,String>();
            brandNameByCustomerId.put('testCustomerId','BETSSON');
            Betsson_Brand_SVC.getBrandIdByCompoundKey(brandNameByCustomerId);
        }
    }
    
}