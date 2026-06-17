public with sharing class ContactControllerExtension {
    private final Contact contact;
    
    public ContactControllerExtension (ApexPages.StandardController stdcontroller){
        this.contact = (Contact) stdcontroller.getRecord();     
    }
    
    public PageReference Dismiss(){
        contact.Display_Segment_Update_Alert__c = false;
        update contact;
        
        PageReference pageref = ApexPages.currentPage();
        pageref.setRedirect(true);
        return pageref;     
    }
}