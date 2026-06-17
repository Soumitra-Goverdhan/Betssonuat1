/**
 * @description       : 
 * @author            : Thiago Balancin
 * @group             : 
 * @last modified on  : 07-12-2021
 * @last modified by  : Thiago Balancin
 * Modifications Log 
 * Ver   Date         Author            Modification
 * 1.0   07-12-2021   Thiago Balancin   Initial Version
**/
trigger TaskTrigger on Task (after delete, after insert, after undelete, after update, before delete, before insert, before update) {

    TriggerHandler.ITrigger handler = new TaskHandler(Trigger.oldMap, Trigger.newMap, Trigger.old, Trigger.new);

    if (Trigger.isBefore){
        handler.bulkBefore();
        if (Trigger.isDelete){
            for (SObject so : Trigger.old){
                handler.beforeDelete(so);
            }
        } else if (Trigger.isInsert){
            for (SObject so : Trigger.new){
                handler.beforeInsert(so);
            }
        } else if (Trigger.isUpdate){
            for (SObject so : Trigger.old){
                handler.beforeUpdate(so, Trigger.newMap.get(so.Id));
            }
        }
        handler.beforePostProcessing();
    } else {
        handler.bulkAfter();
        if (Trigger.isDelete){
            for (SObject so : Trigger.old){
                handler.afterDelete(so);
            }
        } else if (Trigger.isInsert){
            for (SObject so : Trigger.new){
                handler.afterInsert(so);
            }
        } else if (Trigger.isUpdate){
            for (SObject so : Trigger.old){
                handler.afterUpdate(so, Trigger.newMap.get(so.Id));
            }
        }
        if (!Trigger.isDelete) {
            handler.postProcessing();
        }
    }
}