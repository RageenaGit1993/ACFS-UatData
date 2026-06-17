trigger CaseCommentTrigger on CaseComment (before insert,before update) {

    for(CaseComment c : Trigger.New) {
        if(!c.IsPublished)
            c.IsPublished = true;
            c.IsNotificationSelected = true;
    }
}