from django import forms
from .models import Task

class TaskForm(forms.ModelForm):
    class Meta:
        model = Task
        fields = ["title", "description"]
        widgets = {
            "title": forms.TextInput(attrs={"placeholder": "What needs to be done?", "maxlength": 200}),
            "description": forms.Textarea(attrs={"rows": 3, "placeholder": "Add a few details (optional)"}),
        }

    def clean_title(self):
        title = self.cleaned_data["title"].strip()
        if not title:
            raise forms.ValidationError("A task title is required.")
        return title
