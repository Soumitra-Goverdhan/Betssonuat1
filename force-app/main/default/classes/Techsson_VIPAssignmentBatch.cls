//Batch to assign newly created VIPs - To Be removed
public with sharing class Techsson_VIPAssignmentBatch  implements Database.Batchable<sObject>,Schedulable{
    
    public Techsson_VIPAssignmentBatch() {
      
     }
  
    public void execute(SchedulableContext SC) {
        Techsson_VIPAssignmentBatch bcb=new Techsson_VIPAssignmentBatch();
        Database.executeBatch(bcb,20);
    }
    public Database.QueryLocator start(Database.BatchableContext BC){
        String userAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
        Set<String> VIP_SEGMENTS=new Set<String>{System.Label.SEGMENT_VIP_KEYACCOUNT,System.Label.SEGMENT_VIP_DIAMOND};
        String ccrm_userId = Central_CRM__c.getOrgDefaults().UserID__c;
        String soqlQuery='SELECT ID,recordtypeid,createddate,Preferred_KAM__c,Previous_KAM__c,First_Deposit_Date__c,Execute_Batch_Assignment__c,Product_Segment__c,OwnerId,KAM_Profile__c,KAM_Removal_TimeStamp__c,customerGuid__c,Country__c,Brand_Name__c,Status_Update_Date__c,Monthly_Segment__c FROM Contact where RecordTypeId=:userAccount_RecordTypeId'; 
        soqlQuery +=' AND KAM_Profile__c=null';     
        soqlQuery +=' AND Monthly_Segment__c =:VIP_SEGMENTS';
        soqlQuery +=' AND createddate =LAST_N_DAYS:31';
        soqlQuery +=' AND RealmContact__c = false';
        soqlQuery +=' AND ZecureContact__c = false';
        soqlQuery +=' AND customerGuid__c !=null';
        System.debug('soqlQuery********'+soqlQuery);
        return Database.getQueryLocator(soqlQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<Contact> contacts){  
        List<Contact> tobeAssigned = new List<Contact>();
       for(Contact objCon:contacts){
           if((objCon.First_Deposit_Date__c != null && ((objCon.First_Deposit_Date__c.date()).daysBetween(Date.today()) >= 30)) || (objCon.createddate.date()).daysBetween(Date.today()) >= 30){
              if(objCon.Execute_Batch_Assignment__c =true){
               objCon.Execute_Batch_Assignment__c =false;
             }
               tobeAssigned.add(objCon);
           }
           
       }
       
       if(tobeAssigned.size()>0){
           Betsson_Contact_Assignment_SVC.executeContactAssignmentRulesPreferences(tobeAssigned);
       }
    }
    
    public void finish(Database.BatchableContext BC){
    } 
  
}