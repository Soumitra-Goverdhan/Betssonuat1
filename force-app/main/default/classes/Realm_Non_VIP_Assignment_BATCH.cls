public with sharing class Realm_Non_VIP_Assignment_BATCH implements Database.Batchable<sObject>,Schedulable{
    Private static Central_CRM__c ccrm_settings=Central_CRM__c.getOrgDefaults();
    Private static Zecure_CRM__c zecure_settings=Zecure_CRM__c.getOrgDefaults();
    Private static BatchJob__c batch_settings=BatchJob__c.getOrgDefaults();
    Integer batchSize=25;
    String Operation='';
    public Realm_Non_VIP_Assignment_BATCH(){
        this('CUSTOMER_OFF_BOARDING',25);
    }
    public void execute(SchedulableContext sc) {
        Realm_Non_VIP_Assignment_BATCH batch = new Realm_Non_VIP_Assignment_BATCH();
        Database.executeBatch(batch);
    }
    public Realm_Non_VIP_Assignment_BATCH(String  Operation,Integer batchSize){
        this.batchSize=batchSize;
        this.Operation=Operation;
    }
    public Database.QueryLocator start(Database.BatchableContext BC){
        Set<String> VIP_SEGMENTS=new Set<String>{System.Label.SEGMENT_VIP_KEYACCOUNT,System.Label.SEGMENT_VIP_DIAMOND};
        Set<String> non_VIP_OwnerIds=new Set<String>{ccrm_settings.UserID__c,zecure_settings.UserID__c};
        String userAccount_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
        
        Date non_VIP_GracePeriod=Date.today().addMonths(-((!Test.isRunningTest()) ? Integer.valueOf(batch_settings.Grace_Period_To_Re_Assign_Non_VIPs__c):1));
        String soqlQuery='SELECT ID,Name,KAM_Removal_TimeStamp__c,Monthly_Segment__c,RealmContact__c,Previous_KAM__c,customerGuid__c,OwnerId,AccountId,Country__c,Brand_Name__c,Status_Update_Date__c,KAM_Profile__c FROM Contact where RecordTypeId=:userAccount_RecordTypeId ';
        soqlQuery +=' AND KAM_Removal_TimeStamp__c  <:non_VIP_GracePeriod AND KAM_Removal_TimeStamp__c !=null';      
        soqlQuery +=' AND RealmContact__c =true';
        soqlQuery +=' AND OwnerId NOT IN:non_VIP_OwnerIds';
        soqlQuery +=' AND Monthly_Segment__c NOT IN:VIP_SEGMENTS';
        soqlQuery +=' AND customerGuid__c !=null';
        System.debug('soqlQuery********'+soqlQuery);
        return ((Operation != null)) ? Database.getQueryLocator(soqlQuery) : null;
    }

    public void execute(Database.BatchableContext BC, List<Contact> contactRecords){  
            Betsson_Contact_Assignment_SVC.assignContactsToSystemUsers(contactRecords,true);      
    }

    public void finish(Database.BatchableContext BC){
    }
}