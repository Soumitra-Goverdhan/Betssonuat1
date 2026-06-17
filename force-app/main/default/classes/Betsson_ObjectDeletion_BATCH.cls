/* 
About
------
Description: Service class that mass assigns the contacts to the right owners and KAMs
Created Date: JUN 2023

History
-------
Created : JUN 2023 Jyothirmai M

*/
public with sharing class Betsson_ObjectDeletion_BATCH implements Database.Batchable<sObject>{
    String OPERATION_NAME;
    public Betsson_ObjectDeletion_BATCH(){
        this('TASK_DELETION');
    }
    public Betsson_ObjectDeletion_BATCH(String OPERATION_NAME){
        this.OPERATION_NAME=OPERATION_NAME;
    }
    public Database.QueryLocator start(Database.BatchableContext BC){
        
        SchduledObjectDeletion__c sod=SchduledObjectDeletion__c.getOrgDefaults();

        String customerAccount_RecordTypeId=Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Customer_Account').getRecordTypeId();
        Date Customer_AccountCutOffDate=Date.today().addMonths(-(Integer.valueOf(sod.CustomerAccountGrace_Period__c)));
        
        String VIP_Task_RecordTypeId=Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('VIP_Standard_Tasks').getRecordTypeId();
        Date VIP_taskCutOffDate=Date.today().addMonths(-(Integer.valueOf(sod.VIP_Standard_Task_Grace_Period__c)));
        
        String Communication_Task_RecordTypeId=Schema.SObjectType.Task.getRecordTypeInfosByDeveloperName().get('Communication_Task').getRecordTypeId();
        Date Communication_taskCutOffDate=Date.today().addMonths(-(Integer.valueOf(sod.Communication_Task_Grace_Period__c)));
        
        String userAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
        Date UserAccount_contactCutOffDate=Date.today().addMonths(-(Integer.valueOf(sod.UserAccount_Contact_Grace_Period__c)));
        
        String soqlQuery='';
        if(OPERATION_NAME != null && OPERATION_NAME == 'TASK_DELETION' && (sod.Is_VIP_Standard_Task_Deletion_Active__c || sod.Is_Communication_Task_Deletion_Active__c)){
            if(sod.Is_VIP_Standard_Task_Deletion_Active__c && sod.Is_Communication_Task_Deletion_Active__c){
                soqlQuery +='SELECT ID FROM Task where (RecordTypeId =:VIP_Task_RecordTypeId AND ActivityDate <=:VIP_taskCutOffDate) OR (RecordTypeId =:Communication_Task_RecordTypeId AND ActivityDate <=:Communication_taskCutOffDate)';
            }else if((sod.Is_VIP_Standard_Task_Deletion_Active__c)){
                soqlQuery +='SELECT ID FROM Task where RecordTypeId =:VIP_Task_RecordTypeId AND ActivityDate <=:VIP_taskCutOffDate';
            }else if((sod.Is_Communication_Task_Deletion_Active__c)){
                soqlQuery +='SELECT ID FROM Task where RecordTypeId =:Communication_Task_RecordTypeId AND ActivityDate <=:Communication_taskCutOffDate';
            }
        }else if(OPERATION_NAME != null && OPERATION_NAME == 'CONTACT_DELETION' && sod.Is_UserAccount_Contact_Deletion_Active__c){
            soqlQuery +='SELECT ID FROM Contact where RecordTypeId=:userAccount_RecordTypeId AND Hidden_Contact__c=true AND SystemModstamp <=:UserAccount_contactCutOffDate';
        }
        else if(OPERATION_NAME != null && OPERATION_NAME == 'ACCOUNT_DELETION' && sod.Is_CustomerAccountDeletion_Active__c){
            soqlQuery +='SELECT ID FROM Account where RecordTypeId=:customerAccount_RecordTypeId AND SystemModstamp <=:Customer_AccountCutOffDate';
        }
        return Database.getQueryLocator(soqlQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<sObject> records){  
        Set<Id> recordIdsToBeDeleted =new Set<Id>();
        Set<Id> accountIds=new Set<Id>(); 
        for(sObject so: records){
            switch on so {
                when Contact c {
                    recordIdsToBeDeleted.add(c.Id);
                }
                when Task t {
                    recordIdsToBeDeleted.add(t.Id);
                }
                when Account a{
                    accountIds.add(a.Id);
                }
            }
        } 
        if(!accountIds.isEmpty()){
            Map<String, Integer> numberOfContactsByAccountId = new Map<String, Integer>();
            List<AggregateResult> contactsAggResult = [SELECT Count(id) ContactCount,AccountId account FROM Contact WHERE AccountId IN:accountIds GROUP BY AccountId];
            for(AggregateResult con_AR: contactsAggResult) {                
                numberOfContactsByAccountId.put(String.valueOf(con_AR.get('account')), Integer.valueOf(con_AR.get('ContactCount')));               
            }
            Map<String, Integer> numberOfTasksByAccountId = new Map<String, Integer>();
            for(AggregateResult task_AR : [Select Count(Id) TaskCount,WhatId account from Task WHERE WhatId IN:accountIds GROUP BY WhatId]){
                numberOfTasksByAccountId.put(String.valueOf(task_AR.get('account')), Integer.valueOf(task_AR.get('TaskCount')));      
            }
            for(Id accId:accountIds){
                Boolean accToBeDeleted=true;
                if((numberOfContactsByAccountId.containsKey(accId)) && ((Integer)numberOfContactsByAccountId.get(accId) > 0))accToBeDeleted=false;
                if((numberOfTasksByAccountId.containsKey(accId)) && ((Integer)numberOfTasksByAccountId.get(accId) > 0))accToBeDeleted=false;
                if(accToBeDeleted)recordIdsToBeDeleted.add(accId);
            }
        }
        if(!recordIdsToBeDeleted.isEmpty()){
            Database.DeleteResult[] deleteResults = Database.delete(new List<Id>(recordIdsToBeDeleted), false);
            for(Database.DeleteResult dr : deleteResults) {
                if (!dr.isSuccess()) {
                    // Operation failed, so get all errors                
                    for(Database.Error err : dr.getErrors()) {
                        System.debug('######The following error has occurred while deleting the records.#############');                    
                        System.debug('######Code:::'+err.getStatusCode() + '##Message:: ' + err.getMessage());
                        System.debug('######Fields that affected this error: ' + err.getFields());
                    }
                }
            }
        }      
    }
    
    public void finish(Database.BatchableContext BC){
        
    }    
    @InvocableMethod(label='Record Deletion Batch' description='Initiates the hidden contacts and closed tasks Record Deletion Batch' category='Record Deletion')
    public static void runScheduledRecordDeletionBatch(List<Betsson_ObjectDeletion_BATCH.FLOW_Variables_SVC> flowVariables) {
        Betsson_ObjectDeletion_BATCH.FLOW_Variables_SVC fv=flowVariables[0];
        Betsson_ObjectDeletion_BATCH bca= new Betsson_ObjectDeletion_BATCH(fv.Operation);
        ID batchid=DataBase.executeBatch(bca,Integer.valueOf(fv.Batch_Size));
    }
     Public class FLOW_Variables_SVC {
        @InvocableVariable(required=true)
        Public String Operation,Batch_Size; 
    }
}