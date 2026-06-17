trigger BrandDeletion on Brand__c (before delete) {
	for (Brand__c b : Trigger.old){
        try{
            List<Brand_Market_Assignment__c> brandsToDelete = [SELECT ID FROM Brand_Market_Assignment__c WHERE Brand__c =: b.ID];      
            DELETE brandsToDelete;
        }catch(Exception e){
            System.debug(e.getMessage());
        }
    }
}