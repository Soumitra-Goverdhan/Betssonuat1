/* 
About
------
Description: Service class that assigns the  VIP contacts to the right owners and KAMs.
Created Date: Oct 2025
PVIP_CONVERSION: Convert PVIPs into User Accounts
VIP_ASSIGNMENT: Assign the user accounts based on the monthly segment and time window.
DEFAULT_ASSIGNMENT:
History
-------
Created : Oct 2025 Jyothirmai M
//updated to include Previous_KAM__c in query
*/
public with sharing class Betsson_Contact_Assignment_BATCH implements Database.Batchable<sObject> {
    public enum BatchMode { PVIP_CONVERSION,VIP_ASSIGNMENT,DEFAULT_ASSIGNMENT }
    Set<String> non_VIP_OwnerIds=new Set<String>{UTIL_OrgSettings.ccrm_settings.UserID__c,UTIL_OrgSettings.zecure_settings.UserID__c};
    public String userAccount_RecordTypeId = UTIL_OrgSettings.getRecordTypeId_UserAccountsOnContact();
    public String pvip_RecordTypeId=UTIL_OrgSettings.getRecordTypeId_pvipOnContact();
    Set<String> countries, brands;
    Set<Id> contactIds;
    Set<String> exclude_Assignment_List=new Set<String>{System.Label.Churned_List,System.Label.KAM_Main_List};
    BatchMode mode;
    Boolean runNextBatch;
    public Betsson_Contact_Assignment_BATCH() {
        this(BatchMode.PVIP_CONVERSION);
    }
    public Betsson_Contact_Assignment_BATCH(BatchMode mode) {
        this(mode,null);
    }
    public Betsson_Contact_Assignment_BATCH(BatchMode mode,Set<Id> contactIds) {
        this(mode,contactIds,true);
    }
    public Betsson_Contact_Assignment_BATCH(BatchMode mode,Set<Id> contactIds,Boolean runNextBatch) {
        this.mode=mode;
        this.contactIds=contactIds;
        this.runNextBatch=runNextBatch;
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC) {

        Integer pvipConvertDays  = (!Test.isRunningTest()) ? Integer.valueOf(UTIL_OrgSettings.batch_settings.Grace_Period_Convert_PVIP_To_UserAccount__c) : 1;
        Integer pvipBatchDays    = (!Test.isRunningTest()) ? Integer.valueOf(UTIL_OrgSettings.batch_settings.Grace_Period_PVIP_Convert_BatchSelection__c) : 1;
        Integer vipAssignDays    = (!Test.isRunningTest()) ? Integer.valueOf(UTIL_OrgSettings.batch_settings.Grace_Period_VIP_Assign_BatchSelection__c) : 1;

        Date pvipConversionGrace = Date.today().addDays(-pvipConvertDays);
        Date pvipBatchGrace      = Date.today().addDays(-pvipBatchDays);
        Date vipAssignBatchGrace = Date.today().addDays(-vipAssignDays);

        String soql =
            'SELECT Id, RecordTypeId, Email, CreatedDate, Brand_Name__r.CompoundKey__c,' +
            ' Record_Type_Segment_Brand_Group__c,Which_Customer_List__c, Segment_BrandGroup__c, First_Deposit_Date__c,' +
            ' Deposite_Date_For_Assignment__c, Preferred_KAM__c, Execute_Batch_Assignment__c,' +
            ' Product_Segment__c, OwnerId, KAM_Profile__c, KAM_Removal_TimeStamp__c,KAM_Assignment_Count__c,' +
            ' customerGuid__c, Country__c, Brand_Name__c, Status_Update_Date__c,' +
            ' Monthly_Segment__c, Previous_KAM__c FROM Contact WHERE ';

        Set<String> assignmentKeys;
        if (mode == BatchMode.PVIP_CONVERSION) {

            soql += ' SystemModStamp >= :pvipBatchGrace AND RecordTypeId = :pvip_RecordTypeId';
            
            assignmentKeys = Betsson_Contact_AssignmentUtility_SVC.getContactAssignmentKeys('PVIP');          

            if (assignmentKeys == null || assignmentKeys.isEmpty()) {
                soql += ' LIMIT 0';
                return Database.getQueryLocator(soql);
            }
            if (contactIds != null && !contactIds.isEmpty()) soql += ' AND Id IN :contactIds';
            Set<String> conversionKeys = Betsson_Contact_AssignmentUtility_SVC.getSegmentBrandGroupKeys();
            
            soql += ' AND Record_Type_Segment_Brand_Group__c IN :assignmentKeys AND Segment_BrandGroup__c IN :conversionKeys';

            if (!Test.isRunningTest()) {
                soql += ' AND PVIP_Steps_Completed__c = true AND Managed_PVIP__c = true' +
                        ' AND KAM_Assignment_TimeStamp__c <= :pvipConversionGrace' +
                        ' AND customerGuid__c != null';
            }
        }

        if (mode == BatchMode.VIP_ASSIGNMENT) {

            soql += ' SystemModStamp >= :vipAssignBatchGrace AND RecordTypeId = :userAccount_RecordTypeId';

            assignmentKeys = Betsson_Contact_AssignmentUtility_SVC.getContactAssignmentKeys('Users_Accounts');

            if (assignmentKeys == null || assignmentKeys.isEmpty()) {
                soql += ' LIMIT 0';
                return Database.getQueryLocator(soql);
            }
            if (contactIds != null && !contactIds.isEmpty()) soql += ' AND Id IN :contactIds';
            if (countries != null && !countries.isEmpty()) soql += ' AND Country__c IN :countries';
            if (brands != null && !brands.isEmpty()) soql += ' AND Brand_Name__c IN :brands';

            soql += ' AND Record_Type_Segment_Brand_Group__c IN :assignmentKeys';
            soql += ' AND Which_Customer_List__c NOT IN:exclude_Assignment_List';
            soql += ' AND Exclude_KAM_Assignment_Rules__c != true';


            if (!Test.isRunningTest()) soql += ' AND (OwnerId IN :non_VIP_OwnerIds OR KAM_Profile__r.Active__c = false OR Owner.IsActive = false)';

            soql += ' AND customerGuid__c != null';
        }

        System.debug('SOQL Query: ' + soql);
        return Database.getQueryLocator(soql);
    }
    
    public void execute(Database.BatchableContext BC, List<Contact> contacts) {
        List<Contact> assignContacts = new List<Contact>();
        List<Contact> contactsToUpdate = new List<Contact>();
        for (Contact c : contacts) {   
            if (mode == BatchMode.PVIP_CONVERSION) {               
                c.RecordTypeId = userAccount_RecordTypeId;
                c.Is_Managed__c= true; 
                c.Is_VIP__c=true;
                c.Converted_To_VIP__c = true; 
                c.PVIP_Converted_To_UserAccount_At__c=system.now();
                contactsToUpdate.add(c);
            }else if (mode == BatchMode.VIP_ASSIGNMENT) {
                Date assign_VIPs_GracePeriod=Date.today().addDays(-((!Test.isRunningTest()) ? Integer.valueOf(UTIL_OrgSettings.batch_settings.Grace_Period_To_Assign_VIPs__c):1));               
                if(c.Deposite_Date_For_Assignment__c <=assign_VIPs_GracePeriod)assignContacts.add(c);
            }
        }
        
        if (!assignContacts.isEmpty()) {            
            Betsson_Contact_Assignment_SVC.assignKeyAccountManagerOnCustomers(assignContacts);           
        }
        if (!contactsToUpdate.isEmpty()) {
            Database.update(contactsToUpdate, false);
        }
    }
    public void finish(Database.BatchableContext BC){
        if (mode == BatchMode.PVIP_CONVERSION && !Test.isRunningTest()) {
            Set<String> contactAssignmentKeys =Betsson_Contact_AssignmentUtility_SVC.getContactAssignmentKeys('Users_Accounts');
            if( !contactAssignmentKeys.isEmpty()){
               if(runNextBatch) Database.executeBatch(new Betsson_Contact_Assignment_BATCH(BatchMode.VIP_ASSIGNMENT), 50);
            }else{
                mode= BatchMode.VIP_ASSIGNMENT;
            }           
        }
        if (mode == BatchMode.VIP_ASSIGNMENT && !Test.isRunningTest()) {
             if(runNextBatch) Database.executeBatch(new Betsson_Non_VIP_Assignment_BATCH(),50);
        }
    }
    
}