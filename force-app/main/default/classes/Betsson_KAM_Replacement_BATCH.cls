/* 
About
------
Description: Batch class that contains business logic to transfer Contacts and Excluded_Contacts__c from one KAM to another KAM.
Created Date: Feb 2023

History
-------
Created : Feb 2023 Jyothirmai M

*/
public with sharing class Betsson_KAM_Replacement_BATCH implements Database.Batchable<sObject> {
    public String from_KAM_Profile_ID,to_KAM_Profile_ID,OPERANTION;
    Private KAM_Profile__c to_KAM_Profile,from_KAM_Profile;
    Boolean hasPendingReplacementJobs;
    public Betsson_KAM_Replacement_BATCH(String from_KAM_Profile_ID, String to_KAM_Profile_ID){
         this('TRANSFER_CONTACTS',from_KAM_Profile_ID,to_KAM_Profile_ID,false);
    }
    public Betsson_KAM_Replacement_BATCH(String OPERANTION, String from_KAM_Profile_ID, String to_KAM_Profile_ID,Boolean hasPendingReplacementJobs){
        this.OPERANTION=OPERANTION;
        this.from_KAM_Profile_ID=from_KAM_Profile_ID;
        this.to_KAM_Profile_ID=to_KAM_Profile_ID;
        this.hasPendingReplacementJobs=hasPendingReplacementJobs;
        for(KAM_Profile__c kp:[Select Id,Name, KAM__c from KAM_Profile__c where Id=:from_KAM_Profile_ID OR Id=:to_KAM_Profile_ID]){
            if(kp.Id ==from_KAM_Profile_ID)from_KAM_Profile=kp;
            if(kp.Id ==to_KAM_Profile_ID)to_KAM_Profile=kp;
        }
    }
    public Database.QueryLocator start(Database.BatchableContext BC){
        String soqlQuery=null;
        if(OPERANTION =='TRANSFER_CONTACTS') soqlQuery='Select Id, KAM_Profile__c,OwnerId from Contact where KAM_Profile__c=:from_KAM_Profile_ID AND KAM_Profile__c !=:to_KAM_Profile_ID';
        if(OPERANTION =='TRANSFER_EXCLUDED_CONTACTS') soqlQuery='Select Id, Contact__c,Excluded_From__c,Included_to__c,KAM__c from Excluded_Contacts__c where Excluded_From__c=:from_KAM_Profile_ID OR Included_to__c =:from_KAM_Profile_ID';
        return Database.getQueryLocator(soqlQuery);
    }

    public void execute(Database.BatchableContext BC, List<sObject> sObjectRecords){  
        Betsson_KAM_Replacement_SVC.transferRecords(sObjectRecords,from_KAM_Profile,to_KAM_Profile);
    }

    public void finish(Database.BatchableContext BC){ 
        String status=this.hasPendingReplacementJobs?'Partially_Completed':'Completed';
        if(OPERANTION =='TRANSFER_CONTACTS'){
            integer  count= database.countQuery('Select count() from Excluded_Contacts__c where Excluded_From__c=:from_KAM_Profile_ID OR Included_to__c =:from_KAM_Profile_ID');
            if(count > 0){
                Betsson_KAM_Replacement_BATCH b= new Betsson_KAM_Replacement_BATCH('TRANSFER_EXCLUDED_CONTACTS',from_KAM_Profile_ID,to_KAM_Profile_ID,this.hasPendingReplacementJobs);
                Database.executeBatch(b,5);
            }else{
                Database.SaveResult sr=Database.update(new KAM_Profile__c(Id=this.from_KAM_Profile_ID,KAM_Replacement_Status__c=status));
            }
        }else{
            Database.SaveResult sr=Database.update(new KAM_Profile__c(Id=this.from_KAM_Profile_ID,KAM_Replacement_Status__c=status));
        }   
    }
}