/**
 * @description       : 
 * @author            : Thiago Balancin
 * @group             : 
 * @last modified on  : 07-06-2021
 * @last modified by  : Thiago Balancin
 * Modifications Log 
 * Ver   Date         Author            Modification
 * 1.0   07-06-2021   Thiago Balancin   Initial Version
**/
trigger AutoCloseInactivityTasks on Task (after insert) {
    List<Task> task_to_Close = new List<Task>();
    Set<Id> taskWhoId = new Set<Id>();
    Set<Id> taskId = new Set<Id>();

    for (Task task : Trigger.new){
        System.debug('task size-->> ' + task);
        taskWhoId.add(task.WhoId);
        taskId.add(task.Id);
    }

    List<Task> t = [SELECT Id, Subject FROM Task WHERE Category__c='Inactivity' AND WhoId IN: taskWhoId AND Id NOT IN: taskWhoId AND Status = 'Open'];

    for (Task task : Trigger.new){
        
        if (task.Category__c == 'Inactivity' ||  (task.Channel__c == 'Email' && task.Source_User__c == 'KAM')){
            try{
                                
                if(t != null && t.size() > 0){
                    for (Task tsk : t){
                        tsk.Status = 'Completed';
                        tsk.Completed_Automatically__c = true;
                        task_to_Close.add(tsk);
                        //update tsk;
                    }               
                }       
            }catch(Exception e){ return;}    
        }
    }
       update task_to_Close;
}