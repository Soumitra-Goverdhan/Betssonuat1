public class itemAttachment
{
    public Attachment attachment{get; set;}
    public Item__c it{get; set;}
    public Id recordId {get; set;}
    public String tabOpt {get;set;}
    public Boolean newItem{get; set;}
    
  
    public itemAttachment(apexpages.standardcontroller stdCon)
    {
        this.recordId = stdCon.getId();
        if(recordId!=null)
        {
           this.it = (Item__c) selectByName('Item__c','where Id =:recordId');
           newItem=false;
           if(it.image__c==null)
               attachment = new Attachment();
        }
        else
        {
          newItem=true;
          attachment = new Attachment();
          it= new Item__c();
          it.Quantity__c=0;
          it.AvailableQty__c=0;
        }
    }
    

    public void switch(String tab) 
    {
      tabOpt = tab;
    } 
    
    public PageReference saveItem()
    {
        if (newItem)
        {
            it.AvailableQty__c=it.Quantity__c;
            insert it;
            attachment.ParentId = it.id;
            if (attachment.Body!=null)
            {
                insert attachment;
                it.image__c=attachment.id;
                update it;
            }
        }
        else
        {
            update it;
            if(it.image__c==null && attachment.Body!=null)
            {
                attachment.ParentId = it.id;
                insert attachment;
                it.image__c=attachment.id;
                update it;
            }
        }
        PageReference pageRef = new PageReference('/one/one.app#/n/Inventory');
		pageRef.setRedirect(true);
        return pageref;
    }
    
    public PageReference saveAndNewItem()
    {
        if (newItem)
        {
            insert it;
            attachment.ParentId = it.id;
            if (attachment.Body!=null)
            {
                insert attachment;
                it.image__c=attachment.id;
                update it;
            }
        }
        else
        {
            update it;
            if(it.image__c==null && attachment.Body!=null)
            {
                attachment.ParentId = it.id;
                insert attachment;
                it.image__c=attachment.id;
                update it;
            }
        }
        PageReference pageRef = new PageReference('/apex/Item');
		pageRef.setRedirect(true);
        return pageref;
    }
    
    public PageReference cancelItem()
    {
        PageReference pageRef = new PageReference('/one/one.app#/n/Inventory');
		pageRef.setRedirect(true);
        return pageref;

    }
    
 

    public SObject selectByName(String objectName,  String additionalFilters)
    {
        List<String> fieldList = new List<String>(Schema.getGlobalDescribe()
                               .get(objectName).getDescribe().fields.getMap().keySet());
        String fields = String.join(fieldList,',');    
        return (SObject)Database.query(
          'SELECT '+fields+' FROM '+objectName+ ' '+additionalFilters
        );
    } 
}