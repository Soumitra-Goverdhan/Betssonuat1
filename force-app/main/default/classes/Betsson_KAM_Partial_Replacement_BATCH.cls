/* 
About
------
Description: Batch class that contains business logic to transfer selected Contacts and Excluded_Contacts__c from one KAM to another KAM.
Created Date: Mar 2023

History
-------
Created : Mar 2023 Jyothirmai M

*/
public with sharing class Betsson_KAM_Partial_Replacement_BATCH implements Database.Batchable<Reports.ReportDetailRow>{
    public String from_KAM_Profile_ID,to_KAM_Profile_ID,processingReportId,ID_COLUMN_NAME;
    Private Map<String,Integer> columnIndexByColumnName;
    Private KAM_Profile__c to_KAM_Profile,from_KAM_Profile;
    Private Set<String> reportIds;
    Boolean hasPendingReplacementJobs;
    public Betsson_KAM_Partial_Replacement_BATCH(String from_KAM_Profile_ID, String to_KAM_Profile_ID,Set<String> reportIds,String processingReportId,Map<String,Integer> columnIndexByColumnName,Boolean hasPendingReplacementJobs){
        this.processingReportId=processingReportId;
        this.from_KAM_Profile_ID=from_KAM_Profile_ID;
        this.to_KAM_Profile_ID=to_KAM_Profile_ID;
        this.reportIds=reportIds;
        this.columnIndexByColumnName=columnIndexByColumnName;
        this.hasPendingReplacementJobs=hasPendingReplacementJobs;
        for(KAM_Profile__c kp:[Select Id,Name, KAM__c from KAM_Profile__c where Id=:from_KAM_Profile_ID OR Id=:to_KAM_Profile_ID]){
            if(kp.Id ==from_KAM_Profile_ID)from_KAM_Profile=kp;
            if(kp.Id ==to_KAM_Profile_ID)to_KAM_Profile=kp;
        }
    }
    public Iterable<Reports.ReportDetailRow> start(Database.BatchableContext BC){
        Reports.ReportResults results = Reports.ReportManager.runReport(processingReportId,true);
        String factMapKey = 'T!T'; 
        Reports.ReportFactWithDetails factDetails =(Reports.ReportFactWithDetails)results.getFactMap().get(factMapKey);
        return factDetails.getRows();
    }

    public void execute(Database.BatchableContext BC, List<Reports.ReportDetailRow> reportRows){  
        List<sObject> sObjectRecords =new List<sObject>();
        Set<String> record_Ids= new Set<String>();
        System.debug('columnIndexByColumnName*******'+this.columnIndexByColumnName);
        for(Reports.ReportDetailRow row:reportRows){
            List<Reports.ReportDataCell> dataCells=row.getDataCells();
            for(Integer ID_COLUMN_INDEX:columnIndexByColumnName.values()){
                record_Ids.add(String.valueOf(dataCells[ID_COLUMN_INDEX].getValue())); 
            }           
        }
        System.debug('record_Ids*******'+record_Ids);
        sObjectRecords.addAll([Select Id,KAM_Profile__c,OwnerId from Contact where Id IN:record_Ids]);
        sObjectRecords.addAll([Select Id,KAM__c,Excluded_From__c,Included_to__c from Excluded_Contacts__c where Id IN:record_Ids]);
        if(!sObjectRecords.isEmpty())Betsson_KAM_Replacement_SVC.transferRecords(sObjectRecords,from_KAM_Profile,to_KAM_Profile);
    }

    public void finish(Database.BatchableContext BC){ 
        reportIds.remove(processingReportId);
        if(!reportIds.isEmpty()){
            Betsson_KAM_Replacement_SVC.findReportAndRunJob(from_KAM_Profile_ID,to_KAM_Profile_ID,reportIds,hasPendingReplacementJobs);
        }else{
            String status=this.hasPendingReplacementJobs?'Partially_Completed':'Completed';
            Database.SaveResult sr=Database.update(new KAM_Profile__c(Id=this.from_KAM_Profile_ID,KAM_Replacement_Status__c=status));
        }   
    }
}