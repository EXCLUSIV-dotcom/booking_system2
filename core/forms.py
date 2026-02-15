# core/forms.py

from django import forms
from .models import Room, User, Booking


class BookingFilterForm(forms.Form):
    """Форма для поиска и фильтрации бронирований на странице списка."""
    room = forms.ModelChoiceField(
        queryset=Room.objects.all(),
        required=False,
        label="Комната"
    )
    date_from = forms.DateField(
        required=False,
        widget=forms.DateInput(attrs={'type': 'date'}),
        label="Дата от"
    )
    date_to = forms.DateField(
        required=False,
        widget=forms.DateInput(attrs={'type': 'date'}),
        label="Дата до"
    )
    search = forms.CharField(
        max_length=100,
        required=False,
        label="Поиск",
        widget=forms.TextInput(attrs={'placeholder': 'ФИО, цель встречи...'})
    )


class BookingForm(forms.ModelForm):
    """Форма для создания и редактирования отдельного бронирования."""
    class Meta:
        model = Booking
        fields = ['room', 'user', 'start_time', 'end_time', 'purpose', 'status']
        widgets = {
            'start_time': forms.DateTimeInput(attrs={'type': 'datetime-local'}),
            'end_time': forms.DateTimeInput(attrs={'type': 'datetime-local'}),
            'purpose': forms.Textarea(attrs={'rows': 2, 'placeholder': 'Цель встречи'}),
        }

class LoginForm(forms.Form):
    email = forms.EmailField(label="Email")
    password = forms.CharField(widget=forms.PasswordInput(), label="Пароль")