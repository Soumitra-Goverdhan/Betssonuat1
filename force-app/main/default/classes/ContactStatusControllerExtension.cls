public class ContactStatusControllerExtension {
    private final Contact contact;
    
    public ContactStatusControllerExtension(ApexPages.StandardController stdcontroller){
        this.contact = (Contact)stdcontroller.getRecord();
    }
     
    public string getPreferredContactMethod(){
        try{
            return [SELECT Preferred_Contact_Channel__c FROM Account WHERE  Id IN (SELECT AccountId FROM Contact WHERE Id= :contact.Id )].Preferred_Contact_Channel__c;                
        }catch(Exception e){
            return '';
        }
    }
    
    public boolean getCheckExclusivity(){
        try{
            return [SELECT Contact_Channel_Exclusive__c FROM Account WHERE  Id IN (SELECT AccountId FROM Contact WHERE Id= :contact.Id )].Contact_Channel_Exclusive__c;           
         
        }catch(Exception e){
            return false;
        }
    }
    
    public boolean getStatusRed(){
        if (contact.User_Account_Status__c != 'Active' && contact.User_Account_Status__c != 'ExceedNumberOfFailedLogins')
            return true;
        else 
            return false;
    }
    
    public boolean getValueSegGreen(){
        if (contact.Value_Segment__c == 'VIP_Diamond' || contact.Value_Segment__c == 'VIP_KeyAccount')
            return true;
        else
            return false;   
    }
    
    public boolean getValueSegRed(){
        if (contact.Value_Segment__c != 'VIP_Diamond' && contact.Value_Segment__c != 'VIP_KeyAccount' && contact.Value_Segment__c != 'VIP')
            return true;
        else
            return false;   
    }
    
    public Date getUpdatedValueSegmentDate(){
        try{
            Customer_Segment__c segdate= [SELECT Effective_Start_Date__c FROM Customer_Segment__c WHERE Is_Current__c=true AND Contact__c = :contact.Id LIMIT 1];
            return segdate.Effective_Start_Date__c;
        }
        catch(Exception e){
            return null;
        }
        
    }
    
}