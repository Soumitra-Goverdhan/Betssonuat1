/**
 * @description       : 
 * @author            : Thiago Balancin
 * @group             : 
 * @last modified on  : 10-07-2021
 * @last modified by  : Thiago Balancin
 * Modifications Log 
 * Ver   Date         Author            Modification
 * 1.0   07-12-2021   Thiago Balancin   Initial Version
**/
public with sharing class TaskHandler extends TriggerHandler implements TriggerHandler.ITrigger{

    public TaskHandler(Map<Id, SObject> old_map, Map<Id, SObject> new_map, List<SObject> old_list, List<SObject> new_list){
        super(old_map, new_map, old_list, new_list);
    }

    public static boolean isGroupChanged = false;

    public void bulkBefore(){
        if(Trigger.IsInsert){
            AutoCloseTask.CompletedByReplacementKAM(newList);
        }
        if(Trigger.IsUpdate){
            AutoCloseTask.CompletedByReplacementKAM(newList);

        }
        if(Trigger.isDelete){

        }
    }

    public void bulkAfter(){
        if(Trigger.IsUpdate){

        }
        if(trigger.isInsert){
            AutoCloseTask.AutoCloseAllTasks(newList);
        }
    }

    public void beforeInsert(SObject so){
    }

    public void beforeUpdate(SObject old_so, SObject so){
    }

    public void beforeDelete(SObject so){

    }

    public void afterInsert(SObject so){
        System.debug('TaskHandler');
    }

    public void afterUpdate(SObject old_so, SObject so){

    }

    public void afterDelete(SObject so){ }

    public void postProcessing(){

    }

    public void beforePostProcessing(){
    
    }
}