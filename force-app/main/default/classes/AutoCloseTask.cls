/**
* @description       : 
* @author            : Thiago Balancin
* @group             : 
* @last modified on  : 08-04-2021
* @last modified by  : Thiago Balancin
* Modifications Log 
* Ver   Date         Author            Modification
* 1.0   07-13-2021   Thiago Balancin   Initial Version
**/
public without sharing class AutoCloseTask {
    
    
    public static void AutoCloseAllTasks(List<SObject> newList){
        List<Task> newTask_List = new List<Task>();
        newTask_List = (List<Task>) newList;
        
        List<Task> task_toUpdate = new List<Task>();
        Map<Id, Id> taskId_WhoId_Inactive = new Map<Id, Id>();
        Map<Id, Id> taskId_WhoId_NoDeposit = new Map<Id, Id>();
        
        for(Task tsk : newTask_List){
            if(tsk.Category__c == 'Inactivity' || (tsk.Channel__c == 'Email' && tsk.Source_User__c == 'KAM')){
                taskId_WhoId_Inactive.put(tsk.Id, tsk.WhoId);
            }
            
            if(tsk.Category__c=='No Deposit'){
                taskId_WhoId_NoDeposit.put(tsk.Id, tsk.WhoId);
            }
        }
        
        List<Task> inactive_Tasks = new List<Task>();
        inactive_Tasks = [SELECT Id, Subject FROM Task WHERE Category__c='Inactivity' AND WhoId in: taskId_WhoId_Inactive.Values() AND Id NOT IN: taskId_WhoId_Inactive.KeySet() AND Status = 'Open'];
        
        List<Task> noDeposit_Tasks = new List<Task>();
        noDeposit_Tasks = [SELECT Id, Subject FROM Task WHERE Category__c='No Deposit' AND WhoId in: taskId_WhoId_NoDeposit.Values() AND Id NOT IN: taskId_WhoId_NoDeposit.KeySet() AND Status = 'Open'];
        
        
        for (Task tsk : inactive_Tasks){
            tsk.Status = 'Completed';
            tsk.Completed_Automatically__c = true;
            task_toUpdate.add(tsk);
        }         
        
        for (Task tsk : noDeposit_Tasks){
            tsk.Status = 'Completed';
            tsk.Completed_Automatically__c = true;
            task_toUpdate.add(tsk);
        }         
        
        if(task_toUpdate.size()>0){
            Database.SaveResult[] srList = Database.update(task_toUpdate, false);
            
            // Iterate through each returned result
            for (Database.SaveResult sr : srList) {
                if (!sr.isSuccess()) {
                    // Operation failed, so get all errors                
                    for(Database.Error err : sr.getErrors()) {
                        System.debug('The following error has occurred.');                    
                        System.debug(err.getStatusCode() + ': ' + err.getMessage());
                        System.debug('Fields that affected this error: ' + err.getFields());
                    }
                }
            }
        }
        
    }
    
    public static void CompletedByReplacementKAM(List<SObject> newList){
        List<Task> newTask_List = new List<Task>();
        newTask_List = (List<Task>) newList;
        System.debug('newTask_List-->> ' + newTask_List.size());
        
        Id vipStandardRecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByName().get('VIP Standard Tasks').getRecordTypeId();
        Id communicationRecordTypeId = Schema.SObjectType.Task.getRecordTypeInfosByName().get('Communication Task').getRecordTypeId();
        
        
        Map<Id, List<Task>> taskListByWhoId = new Map<Id, List<Task>>(); 
        
        List<Contact> contactList = new List<Contact>();
        
        for(Task tsk : newTask_List){
            if(tsk.Status == 'Completed' && (tsk.RecordTypeId == vipStandardRecordTypeId || tsk.RecordTypeId == communicationRecordTypeId)){
                if(taskListByWhoId.containsKey(tsk.WhoId)) {
                    List<Task> tskList = taskListByWhoId.get(tsk.WhoId);
                    tskList.add(tsk);
                    taskListByWhoId.put(tsk.WhoId, tskList);
                } else {
                    taskListByWhoId.put(tsk.WhoId, new List<Task> { tsk });
                }
            }
        }
        
        contactList = [SELECT Id, Owner_Unvailable__c FROM Contact WHERE Id IN: taskListByWhoId.KeySet()];
        
        for(Contact ct : contactList){
            if(ct.Owner_Unvailable__c == true){
                List<Task> tskList = taskListByWhoId.get(ct.Id);
                for(Task tsk : tskList){
                    tsk.Completed_By_Replacement_KAM__c = true;
                }
                
            }
        }
        
    }
}