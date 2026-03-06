import tkinter as tk
from tkinter import ttk, messagebox
import mysql.connector
from datetime import date
import re

# --- CONFIGURARE BAZA DE DATE ---
DB_CONFIG = {
    'host': "localhost",
    'user': "root",
    'password': "Smechera14",
    'database': "pbd"
}


def get_db():
    return mysql.connector.connect(**DB_CONFIG)


class DBManagerApp:
    def __init__(self, root):
        self.root = root
        self.root.title("SmartTel - Sistem Integrat de Gestiune (ERP)")
        self.root.geometry("1150x750")

        self.center_window()

        # --- STILIZARE (THEME) ---
        self.style = ttk.Style()
        self.style.theme_use('clam')

        bg_color = "#FCE4EC"
        primary_color = "#C2185B"
        accent_color = "#FF4081"
        text_color = "#4A002C"
        button_bg = "#F8BBD0"

        self.root.configure(bg=bg_color)

        self.style.configure("TFrame", background=bg_color)
        self.style.configure("TLabelframe", background=bg_color, relief="groove", bordercolor=primary_color)
        self.style.configure("TLabelframe.Label", font=("Segoe UI", 10, "bold"), foreground=primary_color,
                             background=bg_color)
        self.style.configure("TLabel", background=bg_color, foreground=text_color, font=("Segoe UI", 10))

        self.style.configure("TButton", font=("Segoe UI", 9, "bold"), background=button_bg, foreground=text_color,
                             bordercolor=primary_color)
        self.style.map("TButton",
                       background=[('active', accent_color), ('!disabled', button_bg)],
                       foreground=[('active', 'white'), ('!disabled', text_color)])

        self.style.configure("Treeview", font=("Segoe UI", 10), rowheight=25, background="white",
                             fieldbackground="white", foreground=text_color)
        self.style.configure("Treeview.Heading", font=("Segoe UI", 10, "bold"), background=primary_color,
                             foreground="white", relief="flat")
        self.style.map("Treeview.Heading", background=[('active', accent_color)])

        self.style.configure("TNotebook", background=bg_color)
        self.style.configure("TNotebook.Tab", background=button_bg, foreground=text_color, padding=[10, 5],
                             font=("Segoe UI", 10))
        self.style.map("TNotebook.Tab", background=[("selected", primary_color)], foreground=[("selected", "white")])

        self.status_var = tk.StringVar()
        self.status_var.set("Sistem pregătit. Conexiune activă. 🌸")

        # --- HEADER ---
        header_frame = tk.Frame(root, bg=primary_color, height=60)
        header_frame.pack(fill="x", side="top")
        tk.Label(header_frame, text="SmartTel GESTIUNE | Panou Administrator",
                 font=("Segoe UI", 16, "bold"), bg=primary_color, fg="white", pady=15, padx=20).pack(side="left")

        # --- NOTEBOOK (TABS) ---
        self.notebook = ttk.Notebook(root) #ROUTER
        self.notebook.pack(fill="both", expand=True, padx=15, pady=15)

        self.tab_abonati = ttk.Frame(self.notebook)
        self.notebook.add(self.tab_abonati, text=" 👤 Registru Abonati ")

        self.tab_servicii = ttk.Frame(self.notebook)
        self.notebook.add(self.tab_servicii, text=" 📦 Catalog Servicii ")

        self.tab_relatii = ttk.Frame(self.notebook)
        self.notebook.add(self.tab_relatii, text=" 📝 Contracte Active ")

        # --- INITIALIZARE UNDO STACK ---
        self.undo_stack = []  # Lista (Stiva) care tine minte istoricUL pentru Undo

        # --- INITIALIZARE PAGINI ---
        self.setup_abonati_tab()
        self.setup_servicii_tab()
        self.setup_relatii_tab()

        status_bar = tk.Label(root, textvariable=self.status_var, bd=1, relief=tk.SUNKEN, anchor=tk.W, bg=button_bg,
                              fg=text_color, font=("Segoe UI", 9))
        status_bar.pack(side=tk.BOTTOM, fill=tk.X)

    def center_window(self):
        self.root.update_idletasks()
        width = self.root.winfo_width()
        height = self.root.winfo_height()
        x = (self.root.winfo_screenwidth() // 2) - (width // 2)
        y = (self.root.winfo_screenheight() // 2) - (height // 2)
        self.root.geometry('{}x{}+{}+{}'.format(width, height, x, y))


    # TAB 1: GESTIUNE ABONATI
    def setup_abonati_tab(self):
        main_container = ttk.Frame(self.tab_abonati)
        main_container.pack(fill="both", expand=True, padx=10, pady=10)

        frame_input = ttk.LabelFrame(main_container, text=" Date Personale Client ",
                                     padding=15)  # creeaza chenarul protector
        frame_input.pack(side="left", fill="y", padx=(0, 10))

        self.ent_nume = self.create_input(frame_input, "Nume:", 0)
        self.ent_pren = self.create_input(frame_input, "Prenume:", 1)
        self.ent_cnp = self.create_input(frame_input, "CNP (13 cifre):", 2)
        self.ent_email = self.create_input(frame_input, "Adresă Email:", 3)
        self.ent_tel = self.create_input(frame_input, "Telefon:", 4)
        self.ent_pass = self.create_input(frame_input, "Parolă Acces:", 5, is_pass=False)

        btn_frame = ttk.Frame(frame_input)
        btn_frame.grid(row=6, column=0, columnspan=2, pady=25)

        ttk.Button(btn_frame, text="➕ Adaugă Client", command=self.create_abonat, width=20).grid(row=0, column=0,
                                                                                                 pady=5)
        ttk.Button(btn_frame, text="💾 Salvează Modificări", command=self.update_abonat, width=20).grid(row=1, column=0,
                                                                                                       pady=5)
        ttk.Button(btn_frame, text="🗑️ Șterge Client", command=self.delete_abonat, width=20).grid(row=2, column=0,
                                                                                                  pady=5)
        ttk.Separator(btn_frame, orient='horizontal').grid(row=3, column=0, sticky="ew", pady=10)
        ttk.Button(btn_frame, text="🧹 Golește Formular", command=self.clear_abonat_inputs, width=20).grid(row=4,
                                                                                                          column=0,
                                                                                                          pady=5)

        frame_list = ttk.LabelFrame(main_container, text=" Bază de Date Clienți ", padding=5)
        frame_list.pack(side="right", fill="both", expand=True)

        cols = ("ID", "Nume", "Prenume", "Email", "Telefon", "CNP", "Parola")
        self.tree_ab = ttk.Treeview(frame_list, columns=cols, show='headings')

        for c in cols:
            self.tree_ab.heading(c, text=c)
            self.tree_ab.column(c, anchor="center")

        self.tree_ab.column("ID", width=40, anchor="center")
        self.tree_ab.column("Email", width=150, anchor="center")

        scrollbar = ttk.Scrollbar(frame_list, orient="vertical", command=self.tree_ab.yview)
        self.tree_ab.configure(yscroll=scrollbar.set)

        self.tree_ab.pack(side="left", fill="both", expand=True)
        scrollbar.pack(side="right", fill="y")

        self.tree_ab.bind("<ButtonRelease-1>", self.fill_abonat_inputs)
        self.read_abonati()

    def read_abonati(self):
        for r in self.tree_ab.get_children(): self.tree_ab.delete(
            r)  # inainte de a aduce datele sterge tot ce e afisat in tabel, altfel cand as da refresh datele s-ar duplica
        conn = get_db();
        c = conn.cursor()
        c.execute("SELECT * FROM abonati")  # interogarea care cere toate coloanele si randurile din SQL
        for row in c.fetchall(): self.tree_ab.insert("", "end", values=row)  # iterare si afisare
        conn.close()
        self.status_var.set("Lista clienți actualizată.")  # pune pachetul de date la sfârșitul tabelului vizual.

    def validate_client_input(self, nume, prenume, cnp, email, telefon, parola):
        if not (nume and prenume and cnp and email and telefon and parola):
            messagebox.showwarning("Incomplet", "Toate câmpurile sunt obligatorii!")
            return False
        if any(char.isdigit() for char in nume) or any(char.isdigit() for char in prenume):
            messagebox.showerror("Format Incorect", "Numele și Prenumele nu pot conține cifre!")
            return False
        if not cnp.isdigit() or len(cnp) != 13:
            messagebox.showerror("Format Incorect", "CNP-ul trebuie să conțină exact 13 cifre!")
            return False
        if not telefon.isdigit() or len(telefon) != 10:
            messagebox.showerror("Format Incorect", "Telefonul trebuie să aibă exact 10 cifre!")
            return False
        email_pattern = r'^[\w\.-]+@[\w\.-]+\.\w+$'
        if not re.match(email_pattern, email):
            messagebox.showerror("Format Incorect", "Email invalid!")
            return False
        return True

    def create_abonat(self):
        nume = self.ent_nume.get().strip()  # functia extrage textul pus de mine
        prenume = self.ent_pren.get().strip()
        cnp = self.ent_cnp.get().strip()
        email = self.ent_email.get().strip()
        telefon = self.ent_tel.get().strip()
        parola = self.ent_pass.get().strip()

        if not self.validate_client_input(nume, prenume, cnp, email, telefon, parola):  # aici se verifica validarea
            return

        try:  # inserarea daca se trece de validare
            conn = get_db();  # preia conexiunea
            c = conn.cursor()
            sql = "INSERT INTO abonati (nume, prenume, email, telefon, cnp, parola) VALUES (%s,%s,%s,%s,%s,%s)"  # pregateste SQL ul, %S parameterized queries pt a preveni SQL Injection (atac cibernetic)
            vals = (nume, prenume, email, telefon, cnp, parola)
            c.execute(sql, vals);
            conn.commit();  # salvare, se scrie fizic pe disc
            conn.close()
            self.read_abonati();  # refresh ul , pentru ca noul client introdus sa apara imediat in tabel
            self.clear_abonat_inputs()  # goleste casutele de text si le pregateste pentru urm client
            messagebox.showinfo("Succes", "Client înregistrat.")
        except Exception as e:
            messagebox.showerror("Eroare", str(e))

    def update_abonat(self):
        sel = self.tree_ab.selection()
        if not sel:
            messagebox.showwarning("Atentie", "Selectati un client din tabel pentru a modifica!")
            return

        id_ab = self.tree_ab.item(sel[0])['values'][0]
        nume = self.ent_nume.get().strip()
        prenume = self.ent_pren.get().strip()
        cnp = self.ent_cnp.get().strip()
        email = self.ent_email.get().strip()
        telefon = self.ent_tel.get().strip()
        parola = self.ent_pass.get().strip()

        if not self.validate_client_input(nume, prenume, cnp, email, telefon, parola):
            return

        conn = None
        try:
            conn = get_db();
            c = conn.cursor()
            sql = "UPDATE abonati SET nume=%s, prenume=%s, email=%s, telefon=%s, cnp=%s, parola=%s WHERE id_abonat=%s"
            vals = (nume, prenume, email, telefon, cnp, parola, id_ab)
            c.execute(sql, vals)
            conn.commit()
            messagebox.showinfo("Succes", "Datele au fost salvate!")
            self.read_abonati()
        except Exception as e:
            messagebox.showerror("Eroare Sistem", str(e))
        finally:
            if conn is not None and conn.is_connected():
                conn.close()

    def delete_abonat(self):
        sel = self.tree_ab.selection()
        if not sel:
            messagebox.showwarning("Selecție Lipsă", "Selectați un client.")
            return
        id_ab = self.tree_ab.item(sel[0])['values'][0]
        if messagebox.askyesno("Confirmare",
                               "Sigur ștergeți clientul?"):  # se cere confirmare, ca o masura de siguranta
            conn = get_db();
            c = conn.cursor()
            c.execute("DELETE FROM abonati WHERE id_abonat=%s", (id_ab,))
            conn.commit();
            conn.close()
            self.read_abonati();
            self.clear_abonat_inputs()

    def fill_abonat_inputs(self, event):  # umple casutele cand dau click pe un client
        sel = self.tree_ab.selection()  # afla pe ce rand am dat click
        if not sel: return
        vals = self.tree_ab.item(sel[0])['values']  # extrage datele din acel rand
        self.clear_abonat_inputs()
        self.ent_nume.insert(0, vals[1])
        self.ent_pren.insert(0, vals[2])
        self.ent_email.insert(0, vals[3])
        telefon_str = str(vals[4])
        if len(telefon_str) == 9:
            telefon_str = "0" + telefon_str
        self.ent_tel.insert(0, telefon_str)
        self.ent_cnp.insert(0, vals[5])
        self.ent_pass.insert(0, vals[6])
        # parcurge casutele de sus entry si le umple cu datele extrase. permite utilizatorului sa vada ce modifica fara sa scrie totul de la 0

    def clear_abonat_inputs(self):  # curata casutele ca sa pot scrie altceva
        for ent in [self.ent_nume, self.ent_pren, self.ent_email, self.ent_tel, self.ent_cnp, self.ent_pass]:
            ent.delete(0, tk.END)

    def create_input(self, parent, label, row, is_pass=False):  # creeaza casutele goale la incepu
        ttk.Label(parent, text=label).grid(row=row, column=0, sticky="e", padx=5, pady=8)
        ent = ttk.Entry(parent, width=30)
        if is_pass: ent.config(show="●")
        ent.grid(row=row, column=1, padx=5, pady=8)
        return ent

    # TAB 2: GESTIUNE SERVICII
    def setup_servicii_tab(self):
        main_container = ttk.Frame(self.tab_servicii)
        main_container.pack(fill="both", expand=True, padx=10, pady=10)
        frame_input = ttk.LabelFrame(main_container, text=" Definire Serviciu ", padding=15)
        frame_input.pack(side="left", fill="y", padx=(0, 10))
        self.ent_s_nume = self.create_input(frame_input, "Denumire Serviciu:", 0)
        self.ent_s_desc = self.create_input(frame_input, "Descriere Pachet:", 1)
        self.ent_s_tip = self.create_input(frame_input, "Tip (ex: Voce, Date):", 2)
        self.ent_s_pret = self.create_input(frame_input, "Preț Standard (RON):", 3)
        btn_frame = ttk.Frame(frame_input)
        btn_frame.grid(row=4, column=0, columnspan=2, pady=25)
        ttk.Button(btn_frame, text="➕ Adaugă Serviciu", command=self.create_serviciu, width=20).grid(row=0, column=0,
                                                                                                     pady=5)
        ttk.Button(btn_frame, text="💾 Salvează Modificări", command=self.update_serviciu, width=20).grid(row=1,
                                                                                                         column=0,
                                                                                                         pady=5)
        ttk.Button(btn_frame, text="🗑️ Șterge Serviciu", command=self.delete_serviciu, width=20).grid(row=2, column=0,
                                                                                                      pady=5)
        ttk.Separator(btn_frame, orient='horizontal').grid(row=3, column=0, sticky="ew", pady=10)
        ttk.Button(btn_frame, text="🧹 Golește Formular", command=self.clear_serv_inputs, width=20).grid(row=4, column=0,
                                                                                                        pady=5)

        frame_list = ttk.LabelFrame(main_container, text=" Portofoliu Servicii ", padding=5)
        frame_list.pack(side="right", fill="both", expand=True)
        cols = ("ID", "Nume", "Descriere", "Tip", "Pret")
        self.tree_serv = ttk.Treeview(frame_list, columns=cols, show='headings')
        for c in cols:
            self.tree_serv.heading(c, text=c)
            self.tree_serv.column(c, anchor="center")
        self.tree_serv.column("ID", width=40, anchor="center")
        self.tree_serv.pack(side="left", fill="both", expand=True)
        self.tree_serv.bind("<ButtonRelease-1>", self.fill_serv_inputs)
        self.read_servicii()

    def read_servicii(self):
        for r in self.tree_serv.get_children(): self.tree_serv.delete(r)
        conn = get_db();
        c = conn.cursor()
        c.execute("SELECT * FROM servicii")
        for row in c.fetchall(): self.tree_serv.insert("", "end", values=row)
        conn.close()

    def validate_serviciu_input(self, nume, desc, tip, pret_str):
        if not (nume and desc and tip and pret_str):
            messagebox.showwarning("Incomplet", "Toate câmpurile sunt obligatorii!")
            return False
        try:
            pret_float = float(pret_str)
            if pret_float < 0:
                messagebox.showerror("Eroare Preț", "Prețul nu poate fi negativ!")
                return False
        except ValueError:
            messagebox.showerror("Eroare Preț", "Prețul trebuie să fie un număr valid (fără litere)!")
            return False
        return True

    def create_serviciu(self):
        nume = self.ent_s_nume.get()
        desc = self.ent_s_desc.get()
        tip = self.ent_s_tip.get()
        pret = self.ent_s_pret.get()

        if not self.validate_serviciu_input(nume, desc, tip, pret):
            return

        try:
            conn = get_db();
            c = conn.cursor()
            # Interogare de inserare a noului serviciu
            c.execute("INSERT INTO servicii (nume_serviciu, descriere, tip_serviciu, pret) VALUES (%s,%s,%s,%s)",
                      (nume, desc, tip, pret))
            conn.commit();
            conn.close();  # Salvare fizica in BD
            self.read_servicii();  # Refresh tabel servicii
            self.clear_serv_inputs()
            messagebox.showinfo("Succes", "Serviciu adăugat!")
        except Exception as e:
            messagebox.showerror("Eroare", str(e))

    def update_serviciu(self):
        sel = self.tree_serv.selection()
        if not sel:
            messagebox.showwarning("Selecție", "Selectați un serviciu pentru modificare.")
            return
        id_s = self.tree_serv.item(sel[0])['values'][0]

        nume = self.ent_s_nume.get()
        desc = self.ent_s_desc.get()
        tip = self.ent_s_tip.get()
        pret = self.ent_s_pret.get()

        if not self.validate_serviciu_input(nume, desc, tip, pret):
            return

        try:
            conn = get_db();
            c = conn.cursor()
            # Interogare de actualizare (UPDATE)
            c.execute(
                "UPDATE servicii SET nume_serviciu=%s, descriere=%s, tip_serviciu=%s, pret=%s WHERE id_serviciu=%s",
                (nume, desc, tip, pret, id_s))
            conn.commit();
            conn.close();
            self.read_servicii()
            messagebox.showinfo("Succes", "Serviciu actualizat.")
        except Exception as e:
            messagebox.showerror("Eroare", str(e))

    def delete_serviciu(self):
        sel = self.tree_serv.selection()
        if not sel: return
        id_s = self.tree_serv.item(sel[0])['values'][0]
        conn = get_db();
        c = conn.cursor()
        c.execute("DELETE FROM servicii WHERE id_serviciu=%s", (id_s,))  # Stergere pe baza ID-ului
        conn.commit();
        conn.close();
        self.read_servicii();  # Actualizare lista vizuala
        self.clear_serv_inputs()

    def fill_serv_inputs(self, event):
        # --- FIX BUG: Definim 'sel' inainte sa il verificam! (Corectat) ---
        sel = self.tree_serv.selection()
        if not sel: return

        vals = self.tree_serv.item(sel[0])['values']
        self.clear_serv_inputs()
        # Umplem casutele cu datele din tabel pentru editare
        for i, ent in enumerate([self.ent_s_nume, self.ent_s_desc, self.ent_s_tip, self.ent_s_pret]):
            ent.insert(0, str(vals[i + 1]))

    def clear_serv_inputs(self):
        for ent in [self.ent_s_nume, self.ent_s_desc, self.ent_s_tip, self.ent_s_pret]: ent.delete(0, tk.END)


    # TAB 3: GESTIUNE RELATII (CONTRACTE) - CU UNDO

    def setup_relatii_tab(self):
        main_container = ttk.Frame(self.tab_relatii)
        main_container.pack(fill="both", expand=True, padx=10, pady=10)
        frame_top = ttk.LabelFrame(main_container, text=" Operatiuni Contractuale ", padding=15)
        frame_top.pack(fill="x", padx=10, pady=10)

        ttk.Label(frame_top, text="Client Titular:").grid(row=0, column=0, sticky="e", padx=5, pady=5)
        self.cb_abonat = ttk.Combobox(frame_top, width=35, state="readonly")
        self.cb_abonat.grid(row=0, column=1, padx=5, pady=5)

        ttk.Label(frame_top, text="Pachet Servicii:").grid(row=0, column=2, sticky="e", padx=5, pady=5)
        self.cb_serviciu = ttk.Combobox(frame_top, width=35, state="readonly")
        self.cb_serviciu.grid(row=0, column=3, padx=5, pady=5)

        ttk.Label(frame_top, text="Valoare Contract (RON):").grid(row=1, column=0, sticky="e", padx=5, pady=5)
        self.ent_rel_cost = ttk.Entry(frame_top, width=15)
        self.ent_rel_cost.grid(row=1, column=1, sticky="w", padx=5, pady=5)
        ttk.Label(frame_top, text="(Editabil)").grid(row=1, column=1, padx=100, pady=5)

        btn_fr = ttk.Frame(frame_top)
        btn_fr.grid(row=2, column=0, columnspan=4, pady=15)
        ttk.Button(btn_fr, text="✅ Activează Contract", command=self.create_relatie).pack(side="left", padx=5)
        ttk.Button(btn_fr, text="📝 Modifică Contract", command=self.update_relatie).pack(side="left", padx=5)
        ttk.Button(btn_fr, text="❌ Reziliază Contract", command=self.delete_relatie).pack(side="left", padx=5)

        # --- BUTON UNDO (NOU) ---
        ttk.Button(btn_fr, text="↩️ Undo", command=self.undo_last_action).pack(side="left", padx=5)

        ttk.Button(btn_fr, text="🔄 Actualizează Liste", command=self.refresh_dropdowns).pack(side="left", padx=20)

        frame_table = ttk.LabelFrame(main_container, text=" Registru Contracte Active ", padding=5)
        frame_table.pack(fill="both", expand=True)
        self.tree_rel = ttk.Treeview(frame_table, columns=("ID_Rel", "Abonat", "Serviciu", "Data", "Cost"),
                                     show='headings')
        cols_rel = ["ID_Rel", "Abonat", "Serviciu", "Data", "Cost"]
        for c in cols_rel:
            self.tree_rel.column(c, anchor="center")
        self.tree_rel.heading("ID_Rel", text="ID")
        self.tree_rel.column("ID_Rel", width=40)
        self.tree_rel.heading("Abonat", text="Nume Client")
        self.tree_rel.heading("Serviciu", text="Pachet Activat")
        self.tree_rel.heading("Data", text="Data Semnării")
        self.tree_rel.heading("Cost", text="Valoare Lunară")
        self.tree_rel.pack(side="left", fill="both", expand=True)
        scrolly = ttk.Scrollbar(frame_table, orient="vertical", command=self.tree_rel.yview)
        scrolly.pack(side="right", fill="y")
        self.tree_rel.configure(yscroll=scrolly.set)

        self.tree_rel.bind("<ButtonRelease-1>", self.fill_rel_inputs)

        self.refresh_dropdowns()
        self.read_relatii()

    def refresh_dropdowns(self):
        # Functie pentru actualizarea listelor derulante (Dropdown)
        self.ab_map = {}
        self.serv_map = {}
        conn = get_db()
        c = conn.cursor()
        c.execute("SELECT id_abonat, nume, prenume FROM abonati")
        ab_vals = []
        for r in c.fetchall():
            txt = f"{r[1]} {r[2]} (ID: {r[0]})"
            self.ab_map[txt] = r[0]
            ab_vals.append(txt)
        self.cb_abonat['values'] = ab_vals
        c.execute("SELECT id_serviciu, nume_serviciu, pret FROM servicii")
        s_vals = []
        for r in c.fetchall():
            txt = f"{r[1]} (Std: {r[2]} RON) [ID:{r[0]}]"
            self.serv_map[txt] = (r[0], r[2])
            s_vals.append(txt)
        self.cb_serviciu['values'] = s_vals
        conn.close()

    def create_relatie(self):
        ab_txt = self.cb_abonat.get()
        s_txt = self.cb_serviciu.get()
        custom_cost = self.ent_rel_cost.get()

        if not ab_txt or not s_txt:
            messagebox.showwarning("Informații Lipsă", "Vă rugăm selectați Clientul și Serviciul!")
            return

        # 1. Validare Pret
        try:
            if custom_cost:
                val = float(custom_cost)
                if val < 0:
                    messagebox.showerror("Eroare", "Prețul contractului nu poate fi negativ!")
                    return
        except ValueError:
            messagebox.showerror("Eroare", "Introduceți un preț valid (fără litere)!")
            return

        id_ab = self.ab_map[ab_txt]
        id_serv = self.serv_map[s_txt][0]
        pret = float(custom_cost) if custom_cost else float(self.serv_map[s_txt][1])

        try:
            conn = get_db()
            c = conn.cursor()

            # --- VERIFICARE DUPLICAT ---
            c.execute("SELECT id_abonati_servicii FROM abonati_servicii WHERE id_abonat=%s AND id_serviciu=%s",
                      (id_ab, id_serv))
            rezultat = c.fetchone()

            if rezultat:
                messagebox.showwarning("Duplicat",
                                       f"Clientul are deja serviciul '{s_txt}' activ!\nNu se poate adăuga același serviciu de două ori.")
                conn.close()
                return

            c.execute(
                "INSERT INTO abonati_servicii (id_abonat, id_serviciu, data_activare, cost_lunar) VALUES (%s,%s,%s,%s)",
                (id_ab, id_serv, date.today(), pret))

            # MEMORAM ID-UL NOU CREAT PENTRU UNDO (Adaugare in stiva)
            new_id = c.lastrowid
            self.undo_stack.append({'type': 'INSERT', 'id': new_id})

            conn.commit()
            conn.close()
            self.read_relatii()
            messagebox.showinfo("Succes", "Contract activat cu succes!")
        except Exception as e:
            messagebox.showerror("Eroare", str(e))

    def update_relatie(self):
        sel = self.tree_rel.selection()
        if not sel:
            messagebox.showwarning("Selectie", "Selectati un contract pentru modificare.")
            return
        id_rel = self.tree_rel.item(sel[0])['values'][0]

        ab_txt = self.cb_abonat.get()
        s_txt = self.cb_serviciu.get()
        new_cost = self.ent_rel_cost.get()

        if not ab_txt or not s_txt or not new_cost:
            messagebox.showwarning("Atenție", "Toate câmpurile trebuie completate pentru modificare!")
            return

        # VALIDARE PRET
        try:
            val = float(new_cost)
            if val < 0:
                messagebox.showerror("Eroare", "Prețul contractului nu poate fi negativ!")
                return
        except ValueError:
            messagebox.showerror("Eroare", "Introduceți un preț valid (fără litere)!")
            return

        id_ab = self.ab_map[ab_txt]
        id_serv = self.serv_map[s_txt][0]

        try:
            conn = get_db()
            c = conn.cursor()

            # MEMORAM DATELE VECHI INAINTE DE UPDATE (pentru Undo)
            c.execute("SELECT id_abonat, id_serviciu, cost_lunar FROM abonati_servicii WHERE id_abonati_servicii=%s",
                      (id_rel,))
            old_data = c.fetchone()  # (id_ab, id_serv, cost)

            self.undo_stack.append({
                'type': 'UPDATE',
                'id': id_rel,
                'prev_data': old_data
            })

            sql = "UPDATE abonati_servicii SET id_abonat=%s, id_serviciu=%s, cost_lunar=%s WHERE id_abonati_servicii=%s"
            c.execute(sql, (id_ab, id_serv, new_cost, id_rel))
            conn.commit()
            conn.close()
            self.read_relatii()
            messagebox.showinfo("Succes", "Termenii contractului au fost modificați!")
        except Exception as e:
            messagebox.showerror("Eroare", str(e))

    def read_relatii(self):
        for r in self.tree_rel.get_children(): self.tree_rel.delete(r)
        conn = get_db()
        c = conn.cursor()
        sql = """
              SELECT asv.id_abonati_servicii,
                     CONCAT(a.nume, ' ', a.prenume) as NumeAbonat,
                     s.nume_serviciu,
                     DATE_FORMAT(asv.data_activare, '%Y-%m-%d'),
                     asv.cost_lunar
              FROM abonati_servicii asv
                       JOIN abonati a ON asv.id_abonat = a.id_abonat
                       JOIN servicii s ON asv.id_serviciu = s.id_serviciu
              ORDER BY asv.id_abonati_servicii ASC
              """
        c.execute(sql)
        for row in c.fetchall(): self.tree_rel.insert("", "end", values=row)
        conn.close()

    def delete_relatie(self):
        sel = self.tree_rel.selection()
        if not sel: return
        id_rel = self.tree_rel.item(sel[0])['values'][0]

        if messagebox.askyesno("Confirmare Reziliere", "Sunteți sigur că doriți să anulați acest contract?"):
            try:
                conn = get_db()
                c = conn.cursor()

                # MEMORAM DATELE VECHI INAINTE DE STERGERE (pentru Undo)
                c.execute(
                    "SELECT id_abonat, id_serviciu, data_activare, cost_lunar FROM abonati_servicii WHERE id_abonati_servicii=%s",
                    (id_rel,))
                old_data = c.fetchone()
                if old_data:
                    self.undo_stack.append({'type': 'DELETE', 'data': old_data})

                c.execute("DELETE FROM abonati_servicii WHERE id_abonati_servicii=%s", (id_rel,))
                conn.commit()
                conn.close()
                self.read_relatii()
            except Exception as e:
                messagebox.showerror("Eroare", str(e))

    def fill_rel_inputs(self, event):
        sel = self.tree_rel.selection()
        if not sel: return
        vals = self.tree_rel.item(sel[0])['values']

        # 1. Completare Pret
        self.ent_rel_cost.delete(0, tk.END)
        self.ent_rel_cost.insert(0, str(vals[4]))

        # 2. Completare Automata Dropdown ABONAT
        nume_abonat_tabel = vals[1]
        for val in self.cb_abonat['values']:
            if val.startswith(nume_abonat_tabel):
                self.cb_abonat.set(val)
                break

        # 3. Completare Automata Dropdown SERVICIU
        nume_serviciu_tabel = vals[2]
        for val in self.cb_serviciu['values']:
            if val.startswith(nume_serviciu_tabel):
                self.cb_serviciu.set(val)
                break

    # --- LOGICA UNDO (Functia care anuleaza ultima actiune) ---
    def undo_last_action(self):
        if not self.undo_stack:
            messagebox.showinfo("Info", "Nu există acțiuni recente de anulat!")
            return

        last_action = self.undo_stack.pop()  # Scoate ultima actiune din stiva
        action_type = last_action['type']

        conn = get_db()
        c = conn.cursor()

        try:
            if action_type == 'INSERT':
                # Inversul lui INSERT este DELETE
                # Daca am adaugat ceva, Undo inseamna sa stergem ce am adaugat
                c.execute("DELETE FROM abonati_servicii WHERE id_abonati_servicii=%s", (last_action['id'],))

            elif action_type == 'DELETE':
                # Inversul lui DELETE este INSERT
                # Daca am sters ceva, Undo inseamna sa punem datele la loc
                data = last_action['data']  # (id_ab, id_serv, data_act, cost)
                c.execute(
                    "INSERT INTO abonati_servicii (id_abonat, id_serviciu, data_activare, cost_lunar) VALUES (%s, %s, %s, %s)",
                    (data[0], data[1], data[2], data[3]))

            elif action_type == 'UPDATE':
                # Inversul lui UPDATE este UPDATE cu datele vechi
                prev = last_action['prev_data']
                c.execute(
                    "UPDATE abonati_servicii SET id_abonat=%s, id_serviciu=%s, cost_lunar=%s WHERE id_abonati_servicii=%s",
                    (prev[0], prev[1], prev[2], last_action['id']))

            conn.commit()
            self.read_relatii()  # Refresh la tabel pentru a vedea modificarea
            messagebox.showinfo("Undo", f"Acțiunea {action_type} a fost anulată!")

        except Exception as e:
            messagebox.showerror("Eroare Undo", str(e))
        finally:
            conn.close()


if __name__ == "__main__": #pornirea aplicatiei
    root = tk.Tk()
    app = DBManagerApp(root)
    root.mainloop() #mentine fereastra activa si asculta comenzile utilizatorului