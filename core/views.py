# core/views.py
from django.shortcuts import render, redirect, get_object_or_404
from .models import Booking, User  # ← ОБЯЗАТЕЛЬНО: импортируем User!
from .forms import BookingFilterForm, BookingForm, LoginForm
from django.db.models import Q
import csv
from django.http import HttpResponse


def booking_list(request):
    form = BookingFilterForm(request.GET or None)
    bookings = Booking.objects.select_related('room', 'user').all()

    if form.is_valid():
        room = form.cleaned_data.get('room')
        date_from = form.cleaned_data.get('date_from')
        date_to = form.cleaned_data.get('date_to')
        search_query = form.cleaned_data.get('search')

        if room:
            bookings = bookings.filter(room=room)
        if date_from:
            bookings = bookings.filter(start_time__date__gte=date_from)
        if date_to:
            bookings = bookings.filter(end_time__date__lte=date_to)
        if search_query:
            bookings = bookings.filter(
                Q(user__full_name__icontains=search_query) |
                Q(purpose__icontains=search_query)
            )

    return render(request, 'core/booking_list.html', {
        'bookings': bookings,
        'form': form
    })


def home_redirect(request):
    return redirect('booking_list')


def login_view(request):
    if request.method == 'POST':
        form = LoginForm(request.POST)
        if form.is_valid():
            email = form.cleaned_data['email']
            password = form.cleaned_data['password']
            try:
                user = User.objects.get(email=email, password=password)
                request.session['user_id'] = user.id
                request.session['role'] = user.role.role_name
                return redirect('booking_list')
            except User.DoesNotExist:
                form.add_error(None, "Неверный email или пароль")
    else:
        form = LoginForm()
    return render(request, 'core/login.html', {'form': form})


def logout_view(request):
    request.session.flush()  # ← ЭТА ФУНКЦИЯ БЫЛА ПРОПУЩЕНА!
    return redirect('booking_list')


def booking_create(request):
    if not request.session.get('user_id') or request.session.get('role') != 'admin':
        return redirect('booking_list')
    if request.method == 'POST':
        form = BookingForm(request.POST)
        if form.is_valid():
            form.save()
            return redirect('booking_list')
    else:
        form = BookingForm()
    return render(request, 'core/booking_form.html', {'form': form, 'title': 'Добавить бронирование'})


def booking_edit(request, pk):
    if not request.session.get('user_id') or request.session.get('role') != 'admin':
        return redirect('booking_list')
    booking = get_object_or_404(Booking, pk=pk)
    if request.method == 'POST':
        form = BookingForm(request.POST, instance=booking)
        if form.is_valid():
            form.save()
            return redirect('booking_list')
    else:
        form = BookingForm(instance=booking)
    return render(request, 'core/booking_form.html', {'form': form, 'title': 'Редактировать бронирование'})


def booking_delete(request, pk):
    if not request.session.get('user_id') or request.session.get('role') != 'admin':
        return redirect('booking_list')
    booking = get_object_or_404(Booking, pk=pk)
    if request.method == 'POST':
        booking.delete()
        return redirect('booking_list')
    return redirect('booking_list')
def export_bookings_csv(request):
    # Создаём HTTP-ответ с типом содержимого CSV
    response = HttpResponse(content_type='text/csv; charset=utf-8')
    response['Content-Disposition'] = 'attachment; filename="bookings_report.csv"'

    # Добавляем BOM для корректного отображения кириллицы в Excel
    response.write('\ufeff')

    writer = csv.writer(response)
    # Заголовки
    writer.writerow(['Комната', 'Сотрудник', 'Начало', 'Окончание', 'Цель', 'Статус'])

    # Получаем все бронирования (можно добавить фильтрацию позже)
    bookings = Booking.objects.select_related('room', 'user').all()

    for booking in bookings:
        writer.writerow([
            booking.room.room_name,
            booking.user.full_name,
            booking.start_time.strftime('%d.%m.%Y %H:%M'),
            booking.end_time.strftime('%d.%m.%Y %H:%M'),
            booking.purpose,
            booking.get_status_display()
        ])

    return response