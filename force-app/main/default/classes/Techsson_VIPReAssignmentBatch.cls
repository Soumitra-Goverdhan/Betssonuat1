//Vatch to run for VIPs which qualify for assignment check based on critera in update trigger handler
//To be removed.
public with sharing class Techsson_VIPReAssignmentBatch  implements Database.Batchable<sObject>,Schedulable{
    
    public Techsson_VIPReAssignmentBatch() {
      
     }
    
    public void execute(SchedulableContext SC) {
        Techsson_VIPReAssignmentBatch bcb=new Techsson_VIPReAssignmentBatch();
        Database.executeBatch(bcb,50);
    }
  
    public Database.QueryLocator start(Database.BatchableContext BC){
        String userAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
		Set<String> VIP_SEGMENTS=new Set<String>{System.Label.SEGMENT_VIP_KEYACCOUNT,System.Label.SEGMENT_VIP_DIAMOND};
        String ccrm_userId = Central_CRM__c.getOrgDefaults().UserID__c;
        String soqlQuery='SELECT ID,recordtypeid,createddate,First_Deposit_Date__c,Previous_KAM__c,Preferred_KAM__c,Execute_Batch_Assignment__c,Product_Segment__c,OwnerId,KAM_Profile__c,customerGuid__c,Country__c,Brand_Name__c,Status_Update_Date__c,KAM_Removal_TimeStamp__c,Monthly_Segment__c FROM Contact where RecordTypeId=:userAccount_RecordTypeId'; 
		soqlQuery +=' AND Execute_Batch_Assignment__c = true';
		soqlQuery +=' AND Monthly_Segment__c IN:VIP_SEGMENTS';
        soqlQuery +=' AND ZecureContact__c = false';
		soqlQuery +=' AND RealmContact__c = false';
		soqlQuery +=' AND customerGuid__c !=null';
        System.debug('soqlQuery********'+soqlQuery);
        return Database.getQueryLocator(soqlQuery);
    }
    
    public void execute(Database.BatchableContext BC, List<Contact> contacts){  
	   List<Contact> contactsToUpdate = new List<Contact>();
	   
        
        
		//Check if flag for all the records are updated
      
	  if(contacts.size()>0){
		   Betsson_Contact_Assignment_SVC.executeContactAssignmentRulesPreferences(contacts);
	   }
        
      for(Contact objCon:contacts){
          system.debug('objCon'+objCon);
            if(objCon.Execute_Batch_Assignment__c){
                objCon.Execute_Batch_Assignment__c = false;
                contactsToUpdate.add(objCon);
            }
        }   
	  if(!contactsToUpdate.isEmpty())Database.update(contactsToUpdate, false); 
    }
    
    public void finish(Database.BatchableContext BC){

    } 
  
}