/**
 * @description       : 
 * @author            : Thiago Balancin
 * @group             : 
 * @last modified on  : 07-13-2021
 * @last modified by  : Thiago Balancin
 * Modifications Log 
 * Ver   Date         Author            Modification
 * 1.0   07-06-2021   Thiago Balancin   Initial Version
**/
@isTest(SeeAllData=true)
public with sharing class TestAutoCloseTasks {
    
     public static testMethod void TestAutoCloseInactivityTasks(){

         Contact c= new Contact();
         c.FirstName = 'Madeleine';
         c.LastName = 'Test Markne';
         c.OwnerId = '00524000007TYghAAG';
         c.Email = 'tasha.attard@betssongroup.com';
         c.RecordTypeId = '01224000001111hAAA';
         insert c; 
            
         Task t1 = new Task();
         t1.WhoId = c.Id;
         t1.Status = 'Open';
         t1.OwnerId = '00524000007TYghAAG';
         t1.Category__c = 'Inactivity';
         insert t1;
         
         Task[] ts1 = [Select Id, Status FROM Task WHERE Category__c = 'Inactivity' AND WhoId = :t1.WhoId];
         System.debug('ts1-->> ' + ts1);
         System.assertEquals(ts1.size(), 1);
         System.assertEquals(ts1[0].Status == 'Open', true);
         
         Task t2 = new Task();
         t2.WhoId = c.Id;
         t2.Status = 'Open';
         t2.OwnerId = '00524000007TYghAAG';
         t2.Category__c = 'Inactivity';
         insert t2;
         
         Task[] ts2 = [Select Id, WhoId FROM Task WHERE Category__c = 'Inactivity' AND WhoId = :t1.WhoId];
         System.debug('ts2-->> ' + ts2);
         System.assertEquals(ts2.size(), 2);
         
         Task[] ts3 = [Select Status,Completed_Automatically__c  FROM Task WHERE Id = :t1.Id];
         System.debug('ts3-->> ' + ts3);
         System.assertEquals(true, ts3[0].Status== 'Completed');
         System.assertEquals(ts3[0].Completed_Automatically__c== true, true);
     }
     
     public static testMethod void TestAutoCloseInactivityTasks2(){
        
        Contact c= new Contact();
        c.FirstName = 'Madeleine';
        c.LastName = 'Test Markne';
        c.OwnerId = '00524000007TYghAAG';
        c.Email = 'tasha.attard@betssongroup.com';
        c.RecordTypeId = '01224000001111hAAA';
        insert c;
             
        Task t1 = new Task();
        t1.WhoId = c.Id;
        t1.Status = 'Open';
        t1.OwnerId = '00524000007TYghAAG';
        t1.Category__c = 'Birthday';
        insert t1;
       
        Task t2 = new Task();
        t2.WhoId = c.Id;
        t2.Status = 'Open';
        t2.OwnerId = '00524000007TYghAAG';
        t2.Category__c = 'Inactivity';
        insert t2;
        
        Task[] ts2 = [Select Id FROM Task WHERE Category__c = 'Inactivity' AND WhoId = :t1.WhoId];
        System.assertEquals(ts2.size(), 1);
        
        Task[] ts3 = [Select Status,Completed_Automatically__c  FROM Task WHERE Id = :t1.Id];
        System.assertEquals(ts3[0].Status== 'Open', true);
        System.assertEquals(ts3[0].Completed_Automatically__c== false, true);
        
     }
    
    public static testMethod void TestAutoCloseInactivityTasks3(){
        
        Contact c= new Contact();
        c.FirstName = 'Madeleine';
        c.LastName = 'Test Markne';
        c.OwnerId = '00524000007TYghAAG';
        c.Email = 'tasha.attard@betssongroup.com';
        c.RecordTypeId = '01224000001111hAAA';
        insert c;
             
        Task t1 = new Task();
        t1.WhoId = c.Id;
        t1.Status = 'Open';
        t1.OwnerId = '00524000007TYghAAG';
        t1.Category__c = 'Inactivity';
      
        insert t1;
       
        Task t2 = new Task();
        t2.WhoId = c.Id;
        t2.OwnerId = '00524000007TYghAAG';
        t2.Source_User__c = 'KAM';
        t2.Channel__c = 'Email';
        t2.RecordTypeId='01224000000gRvbAAE';
        insert t2;
        
        Task[] ts2 = [Select Id FROM Task WHERE Category__c = 'Inactivity' AND WhoId = :t1.WhoId];
        System.assertEquals(ts2.size(), 1);
        
        Task[] ts3 = [Select Status,Completed_Automatically__c  FROM Task WHERE Id = :t1.Id];
        System.assertEquals(ts3[0].Status== 'Open', false);
        System.assertEquals(ts3[0].Completed_Automatically__c== true, true);
        
     }
     
     public static testMethod void TestAutoCloseNoDepTasks(){
    
        Contact c= new Contact();
        c.FirstName = 'Madeleine';
        c.LastName = 'Test Markne';
        c.OwnerId = '00524000007TYghAAG';
        c.Email = 'tasha.attard@betssongroup.com';
        c.RecordTypeId = '01224000001111hAAA';
        insert c;
             
        Task t1 = new Task();
        t1.WhoId = c.Id;
        t1.Status = 'Open';
        t1.OwnerId = '00524000007TYghAAG';
        t1.Category__c = 'No Deposit';
        t1.RecordTypeId='01224000000gSMiAAM';
        insert t1;
        
        Task[] ts1 = [Select Id, Status FROM Task WHERE Category__c = 'No Deposit' AND WhoId = :t1.WhoId];
        System.assertEquals(ts1.size(), 1);
        System.assertEquals(ts1[0].Status == 'Open', true);
        
        Task t2 = new Task();
        t2.WhoId = c.Id;
        t2.Status = 'Open';
        t2.OwnerId = '00524000007TYghAAG';
        t2.Category__c = 'No Deposit';
        t2.RecordTypeId='01224000000gSMiAAM';
        insert t2;
        
        Task[] ts2 = [Select Id FROM Task WHERE Category__c = 'No Deposit' AND WhoId = :t1.WhoId];
        System.assertEquals(ts2.size(), 2);
        
        Task[] ts3 = [Select Status,Completed_Automatically__c  FROM Task WHERE Id = :t1.Id];
        System.assertEquals(ts3[0].Status== 'Completed', true);
        System.assertEquals(ts3[0].Completed_Automatically__c== true, true);
     }
     
     public static testMethod void TestAutoCloseNoDepTasks2(){
        
        Contact c= new Contact();
        c.FirstName = 'Madeleine';
        c.LastName = 'Test Markne';
        c.OwnerId = '00524000007TYghAAG';
        c.Email = 'tasha.attard@betssongroup.com';
        c.RecordTypeId = '01224000001111hAAA';
        insert c;
             
        Task t1 = new Task();
        t1.WhoId = c.Id;
        t1.Status = 'Open';
        t1.OwnerId = '00524000007TYghAAG';
        t1.Category__c = 'Birthday';
        t1.RecordTypeId='01224000000gSMiAAM';
        insert t1;
       
        Task t2 = new Task();
        t2.WhoId = c.Id;
        t2.Status = 'Open';
        t2.OwnerId = '00524000007TYghAAG';
        t2.Category__c = 'No Deposit';
        t2.RecordTypeId='01224000000gSMiAAM';
        insert t2;
        
        Task[] ts2 = [Select Id FROM Task WHERE Category__c = 'No Deposit' AND WhoId = :t1.WhoId];
        System.assertEquals(ts2.size(), 1);
        
        Task[] ts3 = [Select Status,Completed_Automatically__c  FROM Task WHERE Id = :t1.Id];
        System.assertEquals(ts3[0].Status== 'Open', true);
        System.assertEquals(ts3[0].Completed_Automatically__c== false, true);
        
     }
    
    public static testMethod void TestAutoCloseNodepTasks3(){
        
        Contact c= new Contact();
        c.FirstName = 'Madeleine';
        c.LastName = 'Test Markne';
        c.OwnerId = '00524000007TYghAAG';
        c.Email = 'tasha.attard@betssongroup.com';
        c.RecordTypeId = '01224000001111hAAA';
        insert c;
             
        Task t1 = new Task();
        t1.WhoId = c.Id;
        t1.Status = 'Open';
        t1.OwnerId = '00524000007TYghAAG';
        t1.Category__c = 'No Deposit';
        t1.RecordTypeId='01224000000gSMiAAM';
        insert t1;
       
        Task t2 = new Task();
        t2.WhoId = c.Id;
        t2.OwnerId = '00524000007TYghAAG';
        t2.Source_User__c = 'KAM';
        t2.Channel__c = 'Email';
        t2.RecordTypeId='01224000000gRvbAAE';
        insert t2;
        
        Task[] ts2 = [Select Id FROM Task WHERE Category__c = 'No Deposit' AND WhoId = :t1.WhoId];
        System.assertEquals(ts2.size(), 1);
        
        Task[] ts3 = [Select Status,Completed_Automatically__c  FROM Task WHERE Id = :t1.Id];
        System.debug('ts3-->> ' + ts3);

        System.assertEquals(ts3[0].Status== 'Open', true);
        System.assertEquals(ts3[0].Completed_Automatically__c== true, false);
        
     }
     
     
}