trigger CountryDeletion on Country__c (before delete) {
    for (Country__c c : Trigger.old){
        try{
            List<Brand_Market_Assignment__c> countriesToDelete = [SELECT ID FROM Brand_Market_Assignment__c WHERE Country__c =: c.ID];      
            DELETE countriesToDelete;
        }catch(Exception e){
            System.debug(e.getMessage());
        }
    }
}