/* 
About
------
Description: Service class that contains business logic to create needed records(Brands, Countries, segmentations, Brand Market Assignemts and KAM Profile exclusion rules etc.) to replace and existing KAM.
Created Date: Feb 2023

History
-------
Created : Feb 2023 Jyothirmai M

*/
public with sharing class Betsson_KAM_Replacement_SVC {
    @InvocableMethod(label='KAM Profile Replacement' description='Initiates the KAM Profile Replacement And Transfter the Records' category='KAM Profile')
    public static void initiateKeyAccountManagerReplacement(List<FLOW_Variables_SVC> flowVariables) {
        FLOW_Variables_SVC fv=flowVariables[0];
        String from_KAM_Profile_ID=fv.from_KAM_Profile_ID;
        String to_KAM_Profile_ID=fv.to_KAM_Profile_ID;
        Boolean isPartialReplacement=fv.isPartialReplacement;
        Boolean hasPendingReplacementJobs=fv.hasPendingReplacementJobs;
        String report_IDs=fv.ReportIds;
        System.debug('*******fv.SelectedBrandAndMarketsRecordIds******'+fv.SelectedBrandAndMarketsRecordIds);
        Map<Id, Brand_Market_Assignment__c> selectedBrandAndMarketAssignments = (fv.SelectedBrandAndMarketsRecordIds !=null) ? new Map<Id, Brand_Market_Assignment__c>([Select Id, KAM_Profile__c,Country__c,Brand__c from Brand_Market_Assignment__c where Id IN:fv.SelectedBrandAndMarketsRecordIds]):new Map<Id, Brand_Market_Assignment__c>();
        /*String from_KAM_Profile_ID_AND_to_KAM_Profile_ID=from_KAM_Profile_ID_AND_to_KAM_Profile_IDs[0];
        String from_KAM_Profile_ID=from_KAM_Profile_ID_AND_to_KAM_Profile_ID.substringBefore('/');
        String to_KAM_Profile_ID=from_KAM_Profile_ID_AND_to_KAM_Profile_ID.substringAfter('/');
        */
        System.debug('*******hasPendingReplacementJobs******'+hasPendingReplacementJobs);
        
        try{
            
            KAM_Profile__c from_KAM_Profile=[Select Id,Name, KAM__c from KAM_Profile__c where Id=:from_KAM_Profile_ID];
            List<KAM_Profile__c> kam_ProfilesToBeUpdated=new List<KAM_Profile__c>();
            kam_ProfilesToBeUpdated.add(new KAM_Profile__c(Id=from_KAM_Profile_ID,KAM_Replacement_Status__c='InProgress'));
            kam_ProfilesToBeUpdated.add(new KAM_Profile__c(Id=to_KAM_Profile_ID,KAM_Replaced__c=from_KAM_Profile.Name));
            Database.update(kam_ProfilesToBeUpdated,false);
            
            Set<Id> selectedCountries=new Set<Id>();
            Set<Id> selectedBrands=new Set<Id>();

            Map<String,Brand_Market_Assignment__c> KAM_Profile_BrandMarketAssignments_ToBeCreated=new Map<String,Brand_Market_Assignment__c>(); 
            Set<String> existingBrandMarketKeys=new Set<String>();
            for(Brand_Market_Assignment__c bma:[Select Id, KAM_Profile__c,Country__c,Brand__c from Brand_Market_Assignment__c where KAM_Profile__c=:from_KAM_Profile_ID OR KAM_Profile__c=:to_KAM_Profile_ID]){
                if(bma.KAM_Profile__c==from_KAM_Profile_ID && ((!isPartialReplacement)||(isPartialReplacement && selectedBrandAndMarketAssignments.containsKey(bma.Id)))){
                    KAM_Profile_BrandMarketAssignments_ToBeCreated.put(to_KAM_Profile_ID+'_'+bma.Country__c+'_'+bma.Brand__c,new Brand_Market_Assignment__c(KAM_Profile__c=to_KAM_Profile_ID,Country__c=bma.Country__c,Brand__c=bma.Brand__c));               
                    selectedCountries.add(bma.Country__c);
                    selectedBrands.add(bma.Brand__c);
                }
                if(bma.KAM_Profile__c==to_KAM_Profile_ID)existingBrandMarketKeys.add(to_KAM_Profile_ID+'_'+bma.Country__c+'_'+bma.Brand__c);
            }

            Map<String,KAM_Profile_Brand__c> KAM_Profile_Brands_ToBeCreated=new Map<String,KAM_Profile_Brand__c>(); 
            Set<String> existingBrandKeys=new Set<String>();
            for(KAM_Profile_Brand__c kpb:[Select Id, KAM_Profile__c,Brand__c from KAM_Profile_Brand__c where KAM_Profile__c=:from_KAM_Profile_ID OR KAM_Profile__c=:to_KAM_Profile_ID]){
                if(kpb.KAM_Profile__c==from_KAM_Profile_ID && selectedBrands.contains(kpb.Brand__c))KAM_Profile_Brands_ToBeCreated.put(to_KAM_Profile_ID+'_'+kpb.Brand__c,new KAM_Profile_Brand__c(KAM_Profile__c=to_KAM_Profile_ID,Brand__c=kpb.Brand__c));
                if(kpb.KAM_Profile__c==to_KAM_Profile_ID)existingBrandKeys.add(to_KAM_Profile_ID+'_'+kpb.Brand__c);
            }
            for(String b:existingBrandKeys)KAM_Profile_Brands_ToBeCreated.remove(b);
            if(!KAM_Profile_Brands_ToBeCreated.isEmpty()) Database.insert(KAM_Profile_Brands_ToBeCreated.values(),false); 

            Map<String,KAM_Profile_Country__c> KAM_Profile_Countries_ToBeCreated=new Map<String,KAM_Profile_Country__c>(); 
            Set<String> existingCountryKeys=new Set<String>();
            for(KAM_Profile_Country__c kpc:[Select Id, KAM_Profile__c,Country__c from KAM_Profile_Country__c where KAM_Profile__c=:from_KAM_Profile_ID OR KAM_Profile__c=:to_KAM_Profile_ID]){
                if(kpc.KAM_Profile__c==from_KAM_Profile_ID && selectedCountries.contains(kpc.Country__c))KAM_Profile_Countries_ToBeCreated.put(to_KAM_Profile_ID+'_'+kpc.Country__c,new KAM_Profile_Country__c(KAM_Profile__c=to_KAM_Profile_ID,Country__c=kpc.Country__c));
                if(kpc.KAM_Profile__c==to_KAM_Profile_ID)existingCountryKeys.add(to_KAM_Profile_ID+'_'+kpc.Country__c);
            }
            for(String c:existingCountryKeys)KAM_Profile_Countries_ToBeCreated.remove(c);
            if(!KAM_Profile_Countries_ToBeCreated.isEmpty()) Database.insert(KAM_Profile_Countries_ToBeCreated.values(),false);

            
            for(String bm:existingBrandMarketKeys)KAM_Profile_BrandMarketAssignments_ToBeCreated.remove(bm);
            if(!KAM_Profile_BrandMarketAssignments_ToBeCreated.isEmpty()) Database.insert(KAM_Profile_BrandMarketAssignments_ToBeCreated.values(),false); 

            Map<String,KAM_Profile_Profile_Exclusion_Rules__c> KAM_Profile_ProfileExclusionRules_ToBeCreated=new Map<String,KAM_Profile_Profile_Exclusion_Rules__c>(); 
            Set<String> existingExclusionKeys=new Set<String>();
            for(KAM_Profile_Profile_Exclusion_Rules__c kpper:[Select Id, KAM_Profile__c,Country_Name__c,Brand_Name__c,Profile_Exclusion_Rules__c from KAM_Profile_Profile_Exclusion_Rules__c where KAM_Profile__c=:from_KAM_Profile_ID OR KAM_Profile__c=:to_KAM_Profile_ID]){
                if(kpper.KAM_Profile__c==from_KAM_Profile_ID)KAM_Profile_ProfileExclusionRules_ToBeCreated.put(to_KAM_Profile_ID+'_'+kpper.Country_Name__c+'_'+kpper.Brand_Name__c+'_'+kpper.Profile_Exclusion_Rules__c,new KAM_Profile_Profile_Exclusion_Rules__c(KAM_Profile__c=to_KAM_Profile_ID,Country_Name__c=kpper.Country_Name__c,Brand_Name__c=kpper.Brand_Name__c,Profile_Exclusion_Rules__c=kpper.Profile_Exclusion_Rules__c));
                if(kpper.KAM_Profile__c==to_KAM_Profile_ID)existingExclusionKeys.add(to_KAM_Profile_ID+'_'+kpper.Country_Name__c+'_'+kpper.Brand_Name__c+'_'+kpper.Profile_Exclusion_Rules__c);
            }
            for(String er:existingBrandMarketKeys)KAM_Profile_ProfileExclusionRules_ToBeCreated.remove(er);
            if(!KAM_Profile_ProfileExclusionRules_ToBeCreated.isEmpty()) Database.insert(KAM_Profile_ProfileExclusionRules_ToBeCreated.values(),false); 
            if(isPartialReplacement){
                if(report_IDs != null){
                    Set<String> reportIds=new Set<String>(report_IDs.split(';'));
                    if(!reportIds.isEmpty())findReportAndRunJob(from_KAM_Profile_ID,to_KAM_Profile_ID,reportIds,hasPendingReplacementJobs);
                }
            }else{
                Betsson_KAM_Replacement_BATCH b= new Betsson_KAM_Replacement_BATCH('TRANSFER_CONTACTS',from_KAM_Profile_ID,to_KAM_Profile_ID,hasPendingReplacementJobs);
                Database.executeBatch(b,5);
            }          
            
        }Catch(Exception e){
            update new KAM_Profile__c(Id=from_KAM_Profile_ID,KAM_Replacement_Status__c='Failed');
            System.debug('Error:Betsson_KAM_Replacement_SVC*********'+e.getMessage()+'****'+e.getStackTraceString());
        }
        
    }
    Public class FLOW_Variables_SVC {
        @InvocableVariable(required=true)
        Public String from_KAM_Profile_ID; 
        @InvocableVariable(required=true)
        Public String to_KAM_Profile_ID;  
        @InvocableVariable
        Public Boolean isPartialReplacement;
        @InvocableVariable
        Public String ReportIds;
        @InvocableVariable
        Public List<String> SelectedBrandAndMarketsRecordIds;
        @InvocableVariable
        Public Boolean hasPendingReplacementJobs;
    }
    public static void transferRecords(List<sObject> sObjectRecords,KAM_Profile__c from_KAM_Profile,KAM_Profile__c to_KAM_Profile) {
        List<Contact> contactsToBeUpdated=new List<Contact>(); 
        List<Excluded_Contacts__c> excludedContactsToBeUpdated=new List<Excluded_Contacts__c>();
        for(sObject so: sObjectRecords){
            switch on so {
                when Contact c {
                    boolean hasToBeUpdated=(c.KAM_Profile__c !=to_KAM_Profile.Id || c.OwnerId !=to_KAM_Profile.KAM__c);
                    if(hasToBeUpdated){
                        if(c.KAM_Profile__c == from_KAM_Profile.Id)c.KAM_Profile__c=to_KAM_Profile.Id; 
                        if(c.OwnerId == from_KAM_Profile.KAM__c)c.OwnerId=to_KAM_Profile.KAM__c; 
                        contactsToBeUpdated.add(c);
                    } 
                }
                when Excluded_Contacts__c ec{
                    boolean hasToBeUpdated=(ec.KAM__c !=to_KAM_Profile.KAM__c || ec.Excluded_From__c !=to_KAM_Profile.Id || ec.Included_to__c !=to_KAM_Profile.Id);
                    if(hasToBeUpdated){
                        if(ec.KAM__c == from_KAM_Profile.KAM__c)ec.KAM__c=to_KAM_Profile.KAM__c; 
                        if(ec.Excluded_From__c == from_KAM_Profile.Id)ec.Excluded_From__c=to_KAM_Profile.Id; 
                        if(ec.Included_to__c == from_KAM_Profile.Id)ec.Included_to__c=to_KAM_Profile.Id; 
                        excludedContactsToBeUpdated.add(ec);
                    }
                }
            }
        }  
        if(!Test.isRunningTest()){
            if(!contactsToBeUpdated.isEmpty()) Database.update(contactsToBeUpdated,false);  
            if(!excludedContactsToBeUpdated.isEmpty()) Database.update(excludedContactsToBeUpdated,false);  
        }
        
    }
    public static void findReportAndRunJob(String from_KAM_Profile_ID, String to_KAM_Profile_ID,Set<String> reportIds,Boolean hasPendingReplacementJobs) {
        String processingReportId=new List<String> (reportIds).get(0);
        Map<String,Integer> columnIndexByColumnName=getRecordIdcolumnIndexByColumnNames(processingReportId);
        if(!columnIndexByColumnName.isEmpty()){
            Betsson_KAM_Partial_Replacement_BATCH b= new Betsson_KAM_Partial_Replacement_BATCH(from_KAM_Profile_ID,to_KAM_Profile_ID,reportIds,processingReportId,columnIndexByColumnName,hasPendingReplacementJobs);
            if(!Test.isRunningTest())Database.executeBatch(b,5);
        }else{
            reportIds.remove(processingReportId);
            if(!reportIds.isEmpty()){
                if(!Test.isRunningTest())findReportAndRunJob(from_KAM_Profile_ID,to_KAM_Profile_ID,reportIds,hasPendingReplacementJobs);
            }else{
                String status=hasPendingReplacementJobs?'Partially_Completed':'Completed';
                Database.SaveResult sr=Database.update(new KAM_Profile__c(Id=from_KAM_Profile_ID,KAM_Replacement_Status__c=status));
            }
        }
    }
    public static Map<String,Integer> getRecordIdcolumnIndexByColumnNames(String reportId) {
        Map<String,Integer> columnIndexByColumnName=new Map<String,Integer>(); 
        Integer index=0;
        for(String column:Reports.ReportManager.runReport(reportId,true).getReportMetadata().getDetailColumns()){
            if(column == 'Contact.Id' || column == 'Excluded_Contacts__c.Id'){
                System.debug('****column*******'+column);
                columnIndexByColumnName.put(column,index);
            }
            index++;
        }
        return columnIndexByColumnName;
    }
}