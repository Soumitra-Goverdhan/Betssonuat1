/* 
About
------
Description: Service class that assigns the non VIP contacts to the system(CCRM & Zecure) owners and KAMs after the Grace Period.
Created Date: May 2023

History
-------
Created : May 2024 Jyothirmai M
//updated to include Previous_KAM__c in query
*/
public with sharing class Betsson_Non_VIP_Assignment_BATCH implements Database.Batchable<sObject>{
    Integer batchSize=25; 
    String Operation='';
    Boolean runNextBatch;
    Set<Id> contactIds;
    Set<String> exclude_Assignment_List=new Set<String>{System.Label.Churned_List,System.Label.KAM_Main_List};
    public Betsson_Non_VIP_Assignment_BATCH(){
        this('PVIP_CUSTOMER_OFF_BOARDING',25);
    }
    public Betsson_Non_VIP_Assignment_BATCH(String  Operation,Integer batchSize){
        this(Operation,batchSize,null);
    }
    public Betsson_Non_VIP_Assignment_BATCH(String  Operation,Integer batchSize,Set<Id> contactIds){
        this(Operation,batchSize,contactIds,true);
    }
    public Betsson_Non_VIP_Assignment_BATCH(String  Operation,Integer batchSize,Set<Id> contactIds,Boolean runNextBatch){
        this.batchSize=batchSize;
        this.Operation=Operation;
        this.contactIds=contactIds;
        this.runNextBatch=runNextBatch; 
    }
    public Database.QueryLocator start(Database.BatchableContext BC) {
        Set<String> nonVipOwnerIds = new Set<String>{UTIL_OrgSettings.ccrm_settings.UserID__c, UTIL_OrgSettings.zecure_settings.UserID__c};

        String userAccountRecordTypeId = UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
        String pvipRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('PVIP').getRecordTypeId();

        Date nonVipBatchSelectionGrace = Date.today().addDays(-((!Test.isRunningTest()) ? Integer.valueOf(UTIL_OrgSettings.batch_settings.Grace_Period_Non_VIP_BatchSelection__c) : 1));
        Date nonVipGrace = Date.today().addMonths(-((!Test.isRunningTest()) ? Integer.valueOf(UTIL_OrgSettings.batch_settings.Grace_Period_To_Re_Assign_Non_VIPs__c) : 1));
        Date offBoardingTaskGrace = Date.today().addDays(-((!Test.isRunningTest()) ? Integer.valueOf(UTIL_OrgSettings.batch_settings.Grace_Period_To_Create_Off_Boarding_Task__c) : 1));

        Set<String> assignmentDayBrandGroups =UTIL_OrgSettings.getValidAssignmentDayBrandGroups();
        Set<String> segmentBrandGroupKeys = Betsson_Contact_AssignmentUtility_SVC.getSegmentBrandGroupKeys();
        if (Operation == null) return null;
        String soql = 'SELECT Id, Name, KAM_Removal_TimeStamp__c, KAM_Profile_Identifier__c, Monthly_Segment__c, RealmContact__c, Previous_KAM__c, customerGuid__c, OwnerId, AccountId, Country__c, Brand_Name__c,Which_Customer_List__c, Status_Update_Date__c, KAM_Profile__c FROM Contact ';
            soql += 'WHERE SystemModStamp >= :nonVipBatchSelectionGrace';

        if (assignmentDayBrandGroups.isEmpty() || segmentBrandGroupKeys.isEmpty()) Operation = 'CUSTOMER_OFF_BOARDING_TASK';
        if (contactIds != null && !contactIds.isEmpty()) soql += ' AND Id IN :contactIds';
        if (Operation == 'PVIP_CUSTOMER_OFF_BOARDING') {
            soql += ' AND RecordTypeId = :pvipRecordTypeId AND Brand_Name__r.Brand_Group__c IN :assignmentDayBrandGroups AND Segment_BrandGroup__c NOT IN :segmentBrandGroupKeys';
            soql += ' AND ((KAM_Removal_TimeStamp__c != null AND KAM_Removal_TimeStamp__c < :nonVipGrace) OR ( KAM_Removal_TimeStamp__c = null AND KAM_Assignment_TimeStamp__c != null AND KAM_Assignment_TimeStamp__c  < :nonVipGrace)OR ( KAM_Removal_TimeStamp__c = null AND KAM_Assignment_TimeStamp__c = null AND CreatedDate  < :nonVipGrace))';            
        } 
        else if (Operation == 'CUSTOMER_OFF_BOARDING') {           
            soql += ' AND RecordTypeId = :userAccountRecordTypeId AND Brand_Name__r.Brand_Group__c IN :assignmentDayBrandGroups AND Segment_BrandGroup__c NOT IN :segmentBrandGroupKeys';
            soql += ' AND KAM_Removal_TimeStamp__c != null AND KAM_Removal_TimeStamp__c < :nonVipGrace';
            soql += ' AND Which_Customer_List__c NOT IN:exclude_Assignment_List';
            soql += ' AND Exclude_KAM_Assignment_Rules__c != true';
        }
        else if (Operation == 'CUSTOMER_OFF_BOARDING_TASK'){
            soql += ' AND RecordTypeId = :userAccountRecordTypeId AND Brand_Name__r.Brand_Group__c IN :assignmentDayBrandGroups AND Segment_BrandGroup__c NOT IN :segmentBrandGroupKeys';
            soql += ' AND KAM_Removal_TimeStamp__c != null AND KAM_Removal_TimeStamp__c < :offBoardingTaskGrace AND RealmContact__c = false';
            soql += ' AND Which_Customer_List__c NOT IN:exclude_Assignment_List';
            soql += ' AND Exclude_KAM_Assignment_Rules__c != true';
        }
        soql += ' AND OwnerId NOT IN :nonVipOwnerIds AND customerGuid__c != null';

        System.debug('soql: ' + soql);
        return Database.getQueryLocator(soql);
    }

    public void execute(Database.BatchableContext BC, List<Contact> contactRecords){  
        if((Operation != null) && (Operation == 'PVIP_CUSTOMER_OFF_BOARDING' || Operation =='CUSTOMER_OFF_BOARDING' )){
            Betsson_Contact_Assignment_SVC.assignContactsToSystemUsers(contactRecords,true);      
        }else if((Operation != null) && (Operation =='CUSTOMER_OFF_BOARDING_TASK')){
            Betsson_Contact_SVC.createCustomerOffBoardingTasks(contactRecords);
        }       
    }

    public void finish(Database.BatchableContext BC) {
        if (Operation == null) return;

        if (Operation == 'PVIP_CUSTOMER_OFF_BOARDING') {
            Map<String, Set<String>> assignmentDaysByBrandGroup = UTIL_OrgSettings.getAssignmentDaysByBrandGroup();
            Boolean hasAssignmentDay = false;

            for (String brandGroup : assignmentDaysByBrandGroup.keySet()) {
                Set<String> days = assignmentDaysByBrandGroup.get(brandGroup);
                if (days != null && !days.isEmpty() &&
                    Betsson_Contact_AssignmentUtility_SVC.isAssignmentDayForBrandGroup(brandGroup, assignmentDaysByBrandGroup)) {
                    hasAssignmentDay = true;
                    break;
                }
            }

            if (hasAssignmentDay) {
               if(runNextBatch) Database.executeBatch(new Betsson_Non_VIP_Assignment_BATCH('CUSTOMER_OFF_BOARDING', this.batchSize), 25);
                return;
            } else {
                Operation = 'CUSTOMER_OFF_BOARDING';
            }
        }

        if (Operation == 'CUSTOMER_OFF_BOARDING') {
            if(runNextBatch) Database.executeBatch(new Betsson_Non_VIP_Assignment_BATCH('CUSTOMER_OFF_BOARDING_TASK', this.batchSize), 25);
        }
    }
}