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
trigger AutoCloseTasks on Task (after insert) {

  List<Task> taskToUpdate = new List<Task>();

  Set<Id> taskWhoId = new Set<Id>();
  Set<Id> taskId = new Set<Id>();

  for (Task task : Trigger.new){
      System.debug('task size-->> ' + task);
      taskWhoId.add(task.WhoId);
      taskId.add(task.Id);
  }

  List<Task> tsk_Inactivity = [SELECT Id, Subject FROM Task WHERE Category__c='Inactivity' AND WhoId IN: taskWhoId AND Id NOT IN: taskWhoId AND Status = 'Open'];  
  List<Task> tsk_NoDeposit = [SELECT Id, Subject FROM Task WHERE Category__c='No Deposit' AND WhoId  IN: taskWhoId AND Id NOT IN: taskWhoId AND Status = 'Open'];


    for (Task task : Trigger.new){

      System.debug('task.Category__c-->> ' + task.Category__c);
      
      if (task.Category__c == 'Inactivity' ||  (task.Channel__c == 'Email' && task.Source_User__c == 'KAM')){
         try{
           
           if(!tsk_Inactivity.isEmpty()){
             for (Task tsk : tsk_Inactivity){
               tsk.Status = 'Completed';
               tsk.Completed_Automatically__c = true;
               System.debug('first tsk-->> ' + tsk);
               taskToUpdate.add(tsk);
             }         
           }       
         }catch(Exception e){ return;}    
      }
      else if(task.Category__c=='No Deposit'){
         try{
           
           if(!tsk_NoDeposit.isEmpty()){
             for (Task tsk : tsk_NoDeposit){
               tsk.Status = 'Completed';
               tsk.Completed_Automatically__c = true;
               System.debug('second tsk-->> ' + tsk);
               taskToUpdate.add(tsk);
             }         
           }       
         }catch(Exception e){ return;}  
      }
     }
    System.debug('taskToUpdate-->> ' + taskToUpdate.size());
    update taskToUpdate;
}