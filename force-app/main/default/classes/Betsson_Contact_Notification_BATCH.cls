/**
About
-----
Description: Batch class to update the notification triggering fields.

* ANNIVERSARY_NOTIFICATION - Next_Anniversary__c
* BIRTHDAY_NOTIFICATION    - Next_Birthday__c

Create date: Jan 2024 Jyothirmai M
*/
public with sharing class Betsson_Contact_Notification_BATCH implements Database.Batchable<sObject>, Database.Stateful {
    Integer batchSize = 25;
    String Operation = '';
    Date todayDate = Date.today();
    private static Central_CRM__c ccrm_settings = Central_CRM__c.getOrgDefaults();
    private static Zecure_CRM__c zecure_settings = Zecure_CRM__c.getOrgDefaults();
    String userAccount_RecordTypeId = UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
    String VIP_Task_RecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('VIP_Standard_Tasks').getRecordTypeId();
    
    public Betsson_Contact_Notification_BATCH() {
        this('ANNIVERSARY_NOTIFICATION', 25);
    }
    public Betsson_Contact_Notification_BATCH(String Operation, Integer batchSize) {
        this.batchSize = batchSize;
        this.Operation = Operation;
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        Set<String> non_VIP_OwnerIds = new Set<String>{ccrm_settings.UserID__c, zecure_settings.UserID__c};
            Date reminderDate = todayDate.addDays(3);
        String soqlQuery = 'SELECT Id,Next_Anniversary__c,Next_Birthday__c,customerGuid__c,RealmContact__c ' +
            'FROM Contact WHERE RecordTypeId=:userAccount_RecordTypeId ';
        
        if (Operation == 'ANNIVERSARY_NOTIFICATION') {
            soqlQuery += ' AND Next_Anniversary__c >= :todayDate AND Next_Anniversary__c <= :reminderDate';
        } else if (Operation == 'BIRTHDAY_NOTIFICATION') {
            soqlQuery += ' AND Next_Birthday__c >= :todayDate AND Next_Birthday__c <= :reminderDate';
        }
        
        
        if (!Test.isRunningTest()) soqlQuery += ' AND OwnerId NOT IN :non_VIP_OwnerIds';
        return Database.getQueryLocator(soqlQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<Contact> contacts) {  
        List<Contact> customersToBeUpdated = new List<Contact>();
        List<Task> tasksToBeCreated = new List<Task>();
        Set<String> existingTaskKeys = new Set<String>();
        
        // Deduplication
        for (Task t : [SELECT Id,WhoId,ActivityDate,Category__c 
                       FROM Task 
                       WHERE WhoId IN :contacts 
                       AND RecordTypeId = :VIP_Task_RecordTypeId 
                       AND (Category__c='Anniversary' OR Category__c='Birthday')]) {
                           existingTaskKeys.add((t.WhoId + '_' + String.valueOf(t.ActivityDate) + '_' + t.Category__c).toUpperCase());
                       }
        
        for (Contact c : [SELECT Id,FirstName,LastName,Next_Anniversary__c,Next_Birthday__c,
                          Brand_Name__c, RealmContact__c,customerGuid__c,AccountId,OwnerId,
                          User_Account_Status__c,Accept_Personal_Contact__c,
                          Owner.Receive_Birthday_Notification__c,Owner.Receive_Anniversary_Notification__c,
                          Owner.IsActive FROM Contact WHERE Id IN :contacts]) {
                              
                              Date eventDate; String category; Boolean notificationFlag;
                              if (Operation == 'ANNIVERSARY_NOTIFICATION') {
                                  eventDate = c.Next_Anniversary__c; category = 'Anniversary'; notificationFlag = c.Owner.Receive_Anniversary_Notification__c;

                              } else {
                                  eventDate = c.Next_Birthday__c; category = 'Birthday'; notificationFlag = c.Owner.Receive_Birthday_Notification__c;

                              }
                              
                              
                              Integer daysDiff = todayDate.daysBetween(eventDate);
                              String task_Key = (c.Id + '_' + String.valueOf(eventDate) + '_' + category).toUpperCase();
                              Boolean taskCreate = (daysDiff >= 0 && daysDiff <= 3 && !existingTaskKeys.contains(task_Key));
                              
                              if (taskCreate && c.User_Account_Status__c == 'Active' && c.Accept_Personal_Contact__c != 'No' 
                                  && notificationFlag && c.Owner.IsActive) {
                                      tasksToBeCreated.add(getTask(c, VIP_Task_RecordTypeId, category, task_Key, eventDate));
                                  }
                              
                              if (daysDiff == 0) {
                                  if (category == 'Anniversary') c.Next_Anniversary__c = eventDate.addYears(1);
                                  else c.Next_Birthday__c = eventDate.addYears(1);
                                  customersToBeUpdated.add(c);
                              }
                          }
        
        if (!customersToBeUpdated.isEmpty()) Database.update(customersToBeUpdated, false);
        if (!tasksToBeCreated.isEmpty()) Database.upsert(tasksToBeCreated, Task.Compound_Key__c, false);
    }
    
    public void finish(Database.BatchableContext BC) {
        if (Operation == 'ANNIVERSARY_NOTIFICATION'){
            Database.executeBatch(new Betsson_Contact_Notification_BATCH('BIRTHDAY_NOTIFICATION', this.batchSize), 25);
        }
        else{
            List<Task> tsk = [SELECT Id,Status,RecordTypeId,ActivityDate 
                              FROM Task 
                              WHERE ActivityDate <= :todayDate.addDays(-5) 
                              AND RecordTypeId =:VIP_Task_RecordTypeId 
                              AND Status='Open' ];
            for (Task t : tsk) {
                t.Status = 'Completed';
                t.Completed_Date__c = Date.today();
                t.Completed_Automatically__c = true;
            }            
            if (!tsk.isEmpty()) update tsk;     
        }
    }
    
    private Task getTask(Contact c, String VIP_Task_RecordTypeId, String Category, String task_Key, Date eventDate) {
        String finalSubject = c.FirstName+' '+c.LastName + ' ' + Category + ' is on ' + eventDate.format();       
        return new Task(
            Brand__c = c.Brand_Name__c, Status = 'Open', Category__c = Category,
            Description = 'This is an automated task.', OwnerId = c.OwnerId, Priority = 'High',
            WhatId = c.AccountId, WhoId = c.Id, ActivityDate = eventDate, RecordTypeId = VIP_Task_RecordTypeId,
            RealmTask__c = c.RealmContact__c, Compound_Key__c = task_Key, Subject = finalSubject
        );
    }
}